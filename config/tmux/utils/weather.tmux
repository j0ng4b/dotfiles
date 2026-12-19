#!/bin/env sh

city=$(scripter location city)

temperature=$(scripter weather temperature)
description=$(scripter weather description)

echo " $city  $temperature°C $description "
