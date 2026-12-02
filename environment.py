import httpx
from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel
from app.core.config import settings
from app.core.security import get_current_user

router = APIRouter()


class EnvironmentData(BaseModel):
    uv_index: float
    aqi: int
    temperature: float
    humidity: float
    wind_speed: float
    rain_probability: int
    weather_description: str
    pm25: float
    pm10: float
    ozone: float
    no2: float
    co: float
    pollen_count: int | None = None
    skin_risk_level: str
    skin_recommendations: list[str]


@router.get("/environment", response_model=EnvironmentData)
async def get_environment_data(
    lat: float = Query(..., description="Latitude"),
    lon: float = Query(..., description="Longitude"),
    current_user: dict = Depends(get_current_user),
):
    weather = await _fetch_weather(lat, lon)
    air = await _fetch_air_quality(lat, lon)
    uv = await _fetch_uv_index(lat, lon)

    uv_index = uv.get("value", 0.0)
    aqi = _calculate_aqi(air)
    temperature = weather.get("main", {}).get("temp", 25.0) - 273.15
    humidity = weather.get("main", {}).get("humidity", 50.0)
    wind_speed = weather.get("wind", {}).get("speed", 0.0) * 3.6
    rain_prob = int(weather.get("pop", 0) * 100)
    description = weather.get("weather", [{}])[0].get("description", "Clear").title()

    pm25 = _get_component(air, "pm2_5")
    pm10 = _get_component(air, "pm10")
    ozone = _get_component(air, "o3")
    no2 = _get_component(air, "no2")
    co = _get_component(air, "co") / 1000

    skin_risk, recs = _skin_assessment(uv_index, aqi, temperature, humidity)

    return EnvironmentData(
        uv_index=round(uv_index, 1),
        aqi=aqi,
        temperature=round(temperature, 1),
        humidity=round(humidity, 1),
        wind_speed=round(wind_speed, 1),
        rain_probability=rain_prob,
        weather_description=description,
        pm25=round(pm25, 1),
        pm10=round(pm10, 1),
        ozone=round(ozone, 1),
        no2=round(no2, 1),
        co=round(co, 2),
        skin_risk_level=skin_risk,
        skin_recommendations=recs,
    )


async def _fetch_weather(lat: float, lon: float) -> dict:
    if not settings.OPENWEATHER_API_KEY:
        return {}
    url = f"https://api.openweathermap.org/data/2.5/forecast?lat={lat}&lon={lon}&appid={settings.OPENWEATHER_API_KEY}&cnt=1"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.get(url)
        if r.status_code == 200:
            data = r.json()
            return data.get("list", [{}])[0]
    return {}


async def _fetch_air_quality(lat: float, lon: float) -> dict:
    if not settings.OPENWEATHER_API_KEY:
        return {}
    url = f"http://api.openweathermap.org/data/2.5/air_pollution?lat={lat}&lon={lon}&appid={settings.OPENWEATHER_API_KEY}"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.get(url)
        if r.status_code == 200:
            data = r.json()
            return data.get("list", [{}])[0]
    return {}


async def _fetch_uv_index(lat: float, lon: float) -> dict:
    if not settings.OPENWEATHER_API_KEY:
        return {"value": 0}
    url = f"https://api.openweathermap.org/data/2.5/uvi?lat={lat}&lon={lon}&appid={settings.OPENWEATHER_API_KEY}"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.get(url)
        if r.status_code == 200:
            return r.json()
    return {"value": 0}


def _calculate_aqi(air_data: dict) -> int:
    components = air_data.get("components", {})
    pm25 = components.get("pm2_5", 0)
    if pm25 < 12: return int(pm25 / 12 * 50)
    if pm25 < 35.4: return int(50 + (pm25 - 12) / 23.4 * 50)
    if pm25 < 55.4: return int(100 + (pm25 - 35.4) / 20 * 50)
    return min(500, int(150 + (pm25 - 55.4) / 50 * 100))


def _get_component(air_data: dict, key: str) -> float:
    return air_data.get("components", {}).get(key, 0.0)


def _skin_assessment(uv: float, aqi: int, temp: float, humidity: float):
    issues = []
    recs = []

    if uv > 8:
        issues.append("extreme UV")
        recs.append("Apply SPF 70+ immediately — extreme UV detected")
    elif uv > 5:
        issues.append("high UV")
        recs.append("Apply SPF 50+ before going outside")

    if aqi > 150:
        issues.append("very poor air quality")
        recs.append("Wear N95 mask and minimize outdoor time")
    elif aqi > 100:
        issues.append("poor air quality")
        recs.append("Wear a mask and use antioxidant skincare")

    if temp > 35:
        recs.append("Drink at least 3.5L water — high heat dehydrates skin")
    if humidity < 30:
        recs.append("Use heavy moisturizer — very low humidity damages skin barrier")
    elif humidity > 80:
        recs.append("Use oil-control products — high humidity increases sebum production")

    if not recs:
        recs.append("Environmental conditions are favorable — maintain normal skincare routine")

    level = "Very High" if len(issues) >= 2 else "High" if issues else "Low"
    return level, recs
