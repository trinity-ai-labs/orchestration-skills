"""Moments are whole seconds since 1970; days and times of day are the centre's own."""

import datetime
import time

DAY = 24 * 60 * 60


def now():
    return int(time.time())


def day_of(moment):
    return datetime.datetime.fromtimestamp(moment).strftime("%Y-%m-%d")


def today():
    return day_of(now())


def days_from(day, count):
    start = datetime.datetime.strptime(day, "%Y-%m-%d")
    return (start + datetime.timedelta(days=count)).strftime("%Y-%m-%d")


def weekday(day):
    """0 for a Monday."""
    return datetime.datetime.strptime(day, "%Y-%m-%d").weekday()


def moment(day, time_of_day="00:00"):
    return int(datetime.datetime.strptime(day + " " + time_of_day, "%Y-%m-%d %H:%M").timestamp())
