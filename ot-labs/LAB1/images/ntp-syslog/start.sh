#!/bin/sh
rsyslogd -n &
exec chronyd -d -x -u root
