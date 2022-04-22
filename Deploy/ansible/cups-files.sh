#!/bin/bash

filename='/tmp/ansible/group_vars/all.yml'
token=$(curl -fs -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
id=$(curl -fs -H "X-aws-ec2-metadata-token: $token" http://169.254.169.254/latest/meta-data/instance-id)

EnvironmentalVar=$(/opt/awscli/bin/aws --region=us-west-2 ec2 describe-tags --filters Name=resource-id,Values=${id} Name=key,Values=Environment --query Tags[*].Value --output text)

if [ ${EnvironmentalVar} == dev ]; then
	tee ${filename} > /dev/null <<EOT
---
cups_daemon_name: cups

# Cups Config
cups_cupsd_conf_template: ../files/cups/cupsd.conf.j2
cups_cups_browsed_conf_template: ../files/cups/cups-browsed.conf.j2
cups_cups_files_conf_template: ../files/cups/cups-files.conf.j2

cups_printers_and_classes_to_be_removed:
  - "test"
cups_printer_list:
  - name: "TEST-PRINTER"
    printer_or_class: "printer"
    info: "HP Laserjet M604 M605 M606 Postscript"
    location: "New Orleans"
    driver: "drv:///sample.drv/laserjet.ppd"
    uri: "socket://10.51.96.45:9100"
  - name: "BPO-PRINTER"
    printer_or_class: "printer"
    info: "HP Laserjet M437-M443 Postscript"
    location: "India"
    driver: "drv:///sample.drv/laserjet.ppd"
    uri: "socket://10.51.96.102:9100"  

cups_class_list:
  - name: "IT_Ops_Printers"
    state: "present"
    location: "helpdesk area"
    info: "black and white printers near helpdesk"
    members:
      - "TEST-PRINTER"
  - name: "IT_Ops_Printers"
    state: "present"
    location: "BPO area"
    info: "black and white printers near helpdesk"
    members:
      - "BPO-PRINTER"    
EOT
expect /tmp/ansible/files/expect-script.exp 10.51.96.45 TEST-PRINTER
expect /tmp/ansible/files/expect-script.exp 10.20.72.243 TESTPRINTER-BURBANK
expect /tmp/ansible/files/expect-script.exp 10.51.96.102 BPO-PRINTER

else [ ${EnvironmentalVar} == qa ];
	tee ${filename} > /dev/null <<EOT
---
cups_daemon_name: cups

# Cups Config
cups_cupsd_conf_template: ../files/cups/cupsd.conf.j2
cups_cups_browsed_conf_template: ../files/cups/cups-browsed.conf.j2
cups_cups_files_conf_template: ../files/cups/cups-files.conf.j2

cups_printers_and_classes_to_be_removed:
  - "TEST-PRINTER"
cups_printer_list:
  - name: "TEST-PRINTER"
    printer_or_class: "printer"
    info: "HP Laserjet M604 M605 M606 Postscript"
    location: "New Orleans"
    driver: "drv:///sample.drv/laserjet.ppd"
    uri: "socket://10.51.96.45:9100"
  - name: "BPO-PRINTER"
    printer_or_class: "printer"
    info: "HP Laserjet M437-M443 Postscript"
    location: "India"
    driver: "drv:///sample.drv/laserjet.ppd"
    uri: "socket://10.51.96.102:9100"  

cups_class_list:
  - name: "IT_Ops_Printers"
    state: "present"
    location: "helpdesk area"
    info: "black and white printers near helpdesk"
    members:
      - "TEST-PRINTER"
  - name: "IT_Ops_Printers"
    state: "present"
    location: "BPO area"
    info: "black and white printers near helpdesk"
    members:
      - "BPO-PRINTER"    
EOT
expect /tmp/ansible/files/expect-script.exp 10.51.96.45 TEST-PRINTER
expect /tmp/ansible/files/expect-script.exp 10.20.72.243 TESTPRINTER-BURBANK
expect /tmp/ansible/files/expect-script.exp 10.51.96.102 BPO-PRINTER
fi

