#!/bin/bash

set -e

[ -d /mnt/fsx/capswin ] || mkdir /mnt/fsx/capswin
[ -d /mnt/fsx/capswin/caps ] || mkdir /mnt/fsx/capswin/caps
[ -d /mnt/fsx/capswin/caps/CLIENTDISK ] || mkdir /mnt/fsx/capswin/caps/CLIENTDISK
[ -d /mnt/fsx/capswin/pai ] || mkdir /mnt/fsx/capswin/pai
[ -d /mnt/fsx/capswin/pai/CLIENTDISK ] || mkdir /mnt/fsx/capswin/pai/CLIENTDISK
[ -d /mnt/fsx/directdeposit ] || mkdir /mnt/fsx/directdeposit
[ -d /mnt/fsx/positivepay ] || mkdir /mnt/fsx/positivepay
[ -d /opt/docs/SymmetryAddressLogs ] || mkdir /opt/docs/SymmetryAddressLogs
[ -d /opt/docs/SymmetryLogs ] || mkdir /opt/docs/SymmetryLogs
[ -d /opt/docs/tmp/chk ] || mkdir /opt/docs/tmp/chk
[ -d /opt/docs/tmp/prntdchk ] || mkdir /opt/docs/tmp/prntdchk
[ -d /mnt/fsx/capswin/ClientAutoSendInvoiceReports ] || mkdir /mnt/fsx/capswin/ClientAutoSendInvoiceReports
