#!/bin/bash

sudo su -s /bin/bash jenkins

ssh-keygen -t rsa -b 4096

cat ~/.ssh/id_rsa.pub