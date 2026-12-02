#!/bin/sh
# Run on the Open vSwitch console in GNS3.
ovs-vsctl set port eth0 trunks=100,200,210   # trunk to OPNsense
ovs-vsctl set port eth1 tag=100                 # PLC1 control NIC
ovs-vsctl set port eth2 tag=90                  # PLC1 fieldbus NIC
ovs-vsctl set port eth3 tag=90                  # field-sim
ovs-vsctl show
ovs-vsctl set port eth5 tag=200   # FUXA HMI
