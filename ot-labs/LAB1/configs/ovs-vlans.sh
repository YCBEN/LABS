#!/bin/sh
# Run on the Open vSwitch console in GNS3.
ovs-vsctl set port eth0 trunks=100,200,210,300,310,400   # trunk to OPNsense
ovs-vsctl set port eth1 tag=100              # PLC1 control NIC
ovs-vsctl set port eth2 tag=90               # PLC1 fieldbus NIC
ovs-vsctl set port eth3 tag=90               # field simulator
ovs-vsctl set port eth5 tag=200              # FUXA HMI
ovs-vsctl set port eth6 tag=210              # EWS
ovs-vsctl show
ovs-vsctl set port eth8 tag=300   # NTP and syslog host
ovs-vsctl set port eth9 tag=300   # MISP cable
ovs-vsctl set port eth11 tag=310   # historian
ovs-vsctl set port eth12 tag=310   # patch repository
ovs-vsctl set port eth13 tag=400   # sandbox
