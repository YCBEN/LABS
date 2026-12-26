#!/bin/sh
# Run on the Open vSwitch console in GNS3.
ovs-vsctl set port eth0 trunks=100,200,210,300,310,400   # trunk to OPNsense
ovs-vsctl set port eth1 tag=100    # PLC1 control NIC
ovs-vsctl set port eth2 tag=90     # PLC1 fieldbus NIC
ovs-vsctl set port eth3 tag=90     # field simulator
ovs-vsctl set port eth5 tag=200    # FUXA HMI
ovs-vsctl set port eth6 tag=210    # EWS
ovs-vsctl set port eth8 tag=300    # NTP and syslog host
ovs-vsctl set port eth9 tag=300    # MISP cable (tap1)
ovs-vsctl set port eth11 tag=310   # historian
ovs-vsctl set port eth12 tag=310   # patch repository
ovs-vsctl set port eth13 tag=400   # sandbox
ovs-vsctl show
# SPAN mirror to Malcolm: trunk and PLC fieldbus, both directions, output on eth7 (no tag)
ovs-vsctl clear Port eth7 tag
ovs-vsctl clear Bridge br0 mirrors
ovs-vsctl -- --id=@o get Port eth7 -- --id=@a get Port eth0 -- --id=@b get Port eth2 -- --id=@m create Mirror name=span0 select-src-port=@a,@b select-dst-port=@a,@b output-port=@o -- set Bridge br0 mirrors=@m
