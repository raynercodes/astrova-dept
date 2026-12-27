"""Turns raw signup counts into the numbers the admin page shows."""
from datetime import date, timedelta
from typing import TypedDict


class DayCount(TypedDict):
    date: str
    count: int


class Metrics(TypedDict):
    total: int
    last_7_days: int
    daily: list[DayCount]


def build_metrics(by_day: dict[str, int], today: date, days: int = 14) -> Metrics:
    """`by_day` maps "YYYY-MM-DD" to signups. Days with none are filled in as 0."""
    window = [(today - timedelta(days=n)).isoformat() for n in range(days - 1, -1, -1)]
    daily: list[DayCount] = [{"date": d, "count": by_day.get(d, 0)} for d in window]
    return {
        "total": sum(by_day.values()),
        "last_7_days": sum(day["count"] for day in daily[-7:]),
        "daily": daily,
    }
