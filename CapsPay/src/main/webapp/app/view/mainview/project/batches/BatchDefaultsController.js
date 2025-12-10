Ext.define('CapsPay.view.mainview.project.batches.BatchDefaultsController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.project-batchdefaults-viewctrl',
    addCount: 0,
    batchId : 0,
    isSave: false,
    fieldRef: '',
    paymentTypes: [],
    payTypes : [],
    dbData: [],
    records: [],
    isCombinedToOneLine: false,
    isExcludeWeekends: false,
    isClose : false,
    view : null,
    isCloseTimecardScreen : false,
    errorWindow : null,
    isAmountList : [],
    isTimecardAvailable : 0,

    onAddPayType: function (btn) {
        var me = this;
        //me.lookupReference('paytype6').show();
        switch (me.addCount) {
            case 0:
                me.lookupReference('paytype6').show();
                me.addCount++;
                break;
            case 1:
                me.lookupReference('paytype7').show();
                me.addCount++;
                break;
            case 2:
                me.lookupReference('paytype8').show();
                me.addCount++;
                break;
            case 3:
                me.lookupReference('paytype9').show();
                me.addCount++;
                break;
            case 4:
                me.lookupReference('paytype10').show();
                me.addCount++;
                break;
            default:
                break;
        }
    },
    onPayTypeBlur: function (field, e) {
        var me = this;
        me.getPayTypeDetailByPayType(field.reference.substring(15));
    },
    onEnterPayTypeDetailByPayType: function (field, e) {
        var me = this;
        if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
            me.getPayTypeDetailByPayType(field.reference.substring(15));
        }
    },
    getPayTypeDetailByPayType: function (fieldRef) {
        var me = this;
        me.fieldRef = fieldRef;
        if (me.lookupReference('payTypeTxtField'.concat(fieldRef)).getValue() != "") {
            var payTypeStore = Helper.getStoreObject("payTypeController/getPayTypeDetailByPayType", 'CapsPay.model.timecard.PayType', {
                'payType': me.lookupReference('payTypeTxtField'.concat(fieldRef)).getValue()
            }, false);
            payTypeStore.load(function (records, operation, success) {
                if (success && operation._response.responseText != '') {
                    var payTypeRecord = Ext.decode(operation._response.responseText);
                    if (payTypeRecord[0] != undefined ) {
                        me.payTypeInformation = payTypeRecord[0];
                        me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue(payTypeRecord[0].payType);
                        me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue(payTypeRecord[0].description);
                        me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue(payTypeRecord[0].payTypeId);
                    } else {
                        Helper.showMessage('info', 'This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.', null, Ext.MessageBox.INFO);
                        me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue('');
                        me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue('');
                        me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue('');

                    }
                }
            });
        } else if (me.lookupReference('payTypeDescription'.concat(me.fieldRef)) != null && me.lookupReference('payTypeDescription'.concat(me.fieldRef)).getValue() == "UNMAPPED") {
            me.lookupReference('payTypeTxtField'.concat(me.fieldRef)).setValue('---');
        } else {
            me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue('');
            me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue('');
            me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue("");
        }

    },
    showPayTypeSearchWindow: function (fieldRef) {
        var me = this;
        fieldRef = fieldRef.substring(1);
        var payTypeSearchView = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow');
        payTypeSearchViewController = payTypeSearchView.getController();
        // pass parent controller to pop up window
        payTypeSearchViewController.batchDefaultsController = me;
        payTypeSearchViewController.isEnableFringes = me.isEnableFringes;
        var payTypeSearchValue = me.lookupReference('payTypeTxtField'.concat(fieldRef)).getValue().trim();
        if (payTypeSearchValue != "") {
            payTypeSearchViewController.lookupReference('payTypeTextField').setValue(payTypeSearchValue);
            var payTypeSearchStore = payTypeSearchViewController.getStore('payTypeSearchList');
            payTypeSearchStore.getProxy().setExtraParams({
                'searchByColumn': payTypeSearchViewController.lookupReference('payTypeSearchCombo').getValue(),
                'searchByValue': payTypeSearchValue,
                'isFringeable': 2
            });
            payTypeSearchStore.load(function (records, operation, success) {
                if (success) {
                    if (payTypeSearchStore.getCount() == 0) {
                        Helper.showMessage('info', 'This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.', null, Ext.MessageBox.INFO);
                        me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue('');
                        me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue('');
                        me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue(''); }
                }
            });
        }
    },
    onEnterPayTypeDetailByPayType: function (field, e) {
        var me = this;
        if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
            me.getPayTypeDetailByPayType(field.reference.substring(15));
        }
    },
    onFindPayTypeBtnClick: function (field, e) {
        var me = this;
        me.fieldRef = field.reference.substring(1);
        me.showPayTypeSearchWindow(me.fieldRef);
    },
    onPayTypeRecordSelect: function (view, record, item, index, e, eOpts) {
        var me = this;
        if (record != undefined) {
            me.batchDefaultsController.lookupReference('payTypeIdTxtField'.concat()).setValue(record.get('payTypeId'));
            me.batchDefaultsController.lookupReference('payTypeTxtField').setValue(record.get('payType'));
            me.batchDefaultsController.lookupReference('payTypeDescription').setValue(record.get('description'));
            me.batchDefaultsController.lookupReference('formPayTypeCodeDescription').setValue(record.get('payType') + ' - ' + record.get('description'));
            // close the window
            me.getView().destroy();
        }
    },
    onBatchDefaultsSave: function () {
        var me = this;
        if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && me.lookupReference('startDate').getValue() != "" && me.lookupReference('endDate').getValue() != "" && Ext.isDate(me.lookupReference("endDate").getValue()) && Ext.isDate(me.lookupReference("startDate").getValue())) {
            var list = [];
            var errorMessage = "";
            var batchWorkEndDate = "";
            var payTypes = [];
            var errorPayTypes = [];
            var count = 0;
            var payUnits = 0;
            var numOfValidRows = 0;
            var rowIdentifiers = [];
            var modifiedRecords = me.lookupReference('batchDefualtsFGrid').getStore().getModifiedRecords();
            var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
            Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].set('workStartDate', Ext.Date.format(new Date(me.lookupReference('startDate').getValue()), 'Y-m-d'));
            Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].set('workEndDate', Ext.Date.format(new Date(me.lookupReference('endDate').getValue()), 'Y-m-d'));
            var batchWorkStartDate = Ext.Date.format(new Date(me.lookupReference('startDate').getValue()), 'Y-m-d');
            var batchWorkEndDate = Ext.Date.format(new Date(me.lookupReference('endDate').getValue()), 'Y-m-d');
            var dateList = [];
            for(var i = 0; i < modifiedRecords.length; i++) {
                dateList.push(modifiedRecords[i].data);
            }
            if(!Ext.isEmpty(dateList)) {
                var result = me.validateDates(dateList);
                if (!Ext.isEmpty(result) && !result.isValid) {
                    Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
                    return;
                }
            }

            for(var i=1;i<11;i++){
                if(me.lookupReference('payTypeTxtField'.concat(i)).getValue() != ""){
                    count++;
                }
            }
            if (count == 0) {
                errorMessage = "Please enter atleast one Pay Type";
            } else {

                for (var i = 0; i < modifiedRecords.length; i++) {
                    if (modifiedRecords[i].data.workStartDate != "" && modifiedRecords[i].data.workEndDate != "" && modifiedRecords[i].data.projectLocationId != undefined) { // need to add projectlocatioid tooo
                        var maxDate = new Date();
                        var minDate = new Date();
                        minDate.setDate(minDate.getDate() - 180);
                        maxDate.setDate(maxDate.getDate() + 180);
                        if (minDate > new Date(modifiedRecords[i].data.workStartDate) || new Date(modifiedRecords[i].data.workStartDate) > maxDate) {
                            errorMessage = "Start Date should be within 6 months range";
                            break;
                        } else if (new Date(modifiedRecords[i].data.workStartDate) > new Date(modifiedRecords[i].data.workEndDate)) {
                            errorMessage = "End Date should be greater than  or equal to Start Date";
                            break;
                        } else if (Ext.Date.diff(new Date(modifiedRecords[i].data.workStartDate), new Date(modifiedRecords[i].data.workEndDate), 'd') > 540) {
                            errorMessage = "Difference between start date and end date can not be more than 18 months";
                            break;
                        } else if (modifiedRecords[i].data.projectLocationId == undefined || (modifiedRecords[i].data.projectLocationId == 0 && modifiedRecords[i].data.locationCode == "")) {
                            errorMessage = "Please select a location";
                            break;
                        } else {
                            numOfValidRows++;
                            var units = 0;
                            for (var j = 1; j < 11; j++) {
                                var selectedData = {};
                                if (modifiedRecords[i].get('payUnits'.concat(j)) != 0.00 && modifiedRecords[i].get('payUnits'.concat(j)) != null) {
                                    if (me.lookupReference('payTypeTxtField'.concat(j)).getValue() != "" && me.lookupReference('payTypeDescription'.concat(j)).getValue() != "" && me.lookupReference('payTypeIdTxtField'.concat(j)).getValue() != "") {
                                        units++;
                                        if (!rowIdentifiers.includes(i + 1)) {
                                            rowIdentifiers.push(i + 1);
                                        }
                                        payUnits = payUnits < units ? units : payUnits;
                                        selectedData.batchGrossDefaultId = modifiedRecords[i].get('batchGrossDefaultId');
                                        selectedData.batchId = batchId;
                                        if (modifiedRecords[i].data.projectLocationId == 0) {
                                            selectedData.isHomeState = 1;
                                            selectedData.projectLocationId = null;
                                        } else {
                                            selectedData.isHomeState = 0;
                                            selectedData.projectLocationId = modifiedRecords[i].data.projectLocationId;
                                        }
                                        selectedData.locationCode = modifiedRecords[i].data.locationCode;
                                        selectedData.isCombinedToOneLine = me.lookupReference('isCombinedToOneLine').getValue() == true ? 1 : 0;
                                        selectedData.isExcludeWeekends = me.lookupReference('isExcludeWeekends').getValue() == true ? 1 : 0;
                                        selectedData.workStartDate = Ext.Date.format(new Date(modifiedRecords[i].data.workStartDate), 'Y-m-d');
                                        selectedData.workEndDate = Ext.Date.format(new Date(modifiedRecords[i].data.workEndDate), 'Y-m-d');
                                        selectedData.batchWorkStartDate = batchWorkStartDate;
                                        selectedData.batchWorkEndDate = batchWorkEndDate;
                                        selectedData.paymentTypeId = me.lookupReference('payTypeIdTxtField'.concat(j)).getValue();
                                        selectedData.payType = me.lookupReference('payTypeTxtField'.concat(j)).getValue();
                                        selectedData.columnIdentifier = j;
                                        selectedData.payDescription = me.lookupReference('payTypeDescription'.concat(j)).getValue();
                                        if (modifiedRecords[i].get('payUnits'.concat(j)).length > 9) {
                                            errorMessage = "Units can not be more than 9 digits";
                                            break;
                                        }
                                        if (me.lookupReference('amt'.concat(j)).getValue()) {
                                            selectedData.amount = modifiedRecords[i].get('payUnits'.concat(j))
                                            selectedData.units = 0;
                                        } else {
                                            selectedData.amount = 0;
                                            selectedData.units = modifiedRecords[i].get('payUnits'.concat(j))
                                        }
                                        selectedData.updatedBy = Helper.getLoginUserId();
                                        selectedData.updatedUserName = Helper.getLoginData().userId;
                                        selectedData.updatedOn = new Date();
                                        selectedData.identifier = i + 1;

                                        list.push(selectedData);
                                    } else {
                                        errorMessage = "Pay Type must be a valid pay type!";
                                        break;
                                    }
                                }
                                if (i == 0 && me.lookupReference('payTypeTxtField'.concat(j)).getValue() != "") {
                                    payTypes.push(me.lookupReference('payTypeTxtField'.concat(j)).getValue());
                                }
                            }
                        }
                    } else {
                        errorMessage = "Please enter start date, end date and work location";
                        break;
                    }
                }
            }
            if(count < payUnits){
                errorMessage = "Please enter pay types for all pay units";
            }
            if(numOfValidRows != rowIdentifiers.length){
                errorMessage = "Please enter pay units for all the rows";
            }
            for(var k=0;k<payTypes.length-1;k++){
                for(var l=k+1;l<payTypes.length;l++){
                    if(payTypes[k] == payTypes[l]){
                        errorPayTypes.push(payTypes[k]);
                    }
                }
            }
            if(errorPayTypes.length != 0){
                errorPayTypes = Ext.Array.unique(errorPayTypes);
                me.ErrorWindow('Warning', 'Duplicate payment type detected. This will result in duplicate wages being added to the timecard. Proceed?','YES',function(btn){
                    if(btn == 'ok'){
                        me.showProgressWindow('Saving, Please wait','Saving Batch Default Details...');
                        Ext.Ajax.request({
                            url: 'batchController/saveOrUpdateBatchDefaultDetail',
                            timeout: 360000,
                            method: 'POST',
                            jsonData: list,
                            success: function (response, opts) {
                                var data = Ext.decode(response.responseText);
                                var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
                                for(var i=1;i<11;i++){
                                    me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                                    me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                                    me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                                    me.lookupReference('amt'.concat(i)).setValue(false);
                                    i > 5 ?me.lookupReference('payUnits'.concat(i)).hide():me.lookupReference('payUnits'.concat(i)).show();
                                }
                                if (data[0].timecardPaidGrossHeaderDtos != null && data[0].timecardPaidGrossHeaderDtos.length > 0) {
                                    var timecardPaidGrossHeaderDtos = data[0].timecardPaidGrossHeaderDtos;
                                    me.sendAjaxRequestForCheckForExistingTimecards('batchController/updatePaidGrossForTimecards', timecardPaidGrossHeaderDtos);
                                }
                                Ext.MessageBox.hide()
                                me.loadbatchdefaultsData(data);
                            }, failure: function (response) {
                                Ext.MessageBox.hide();
                                if (response.responseText) {
                                    Ext.Msg.alert('Error', response.responseText);
                                }
                            }
                        });
                    }
                },null,null,null,false);
            } else  if(errorMessage != ""){
                me.ErrorWindow('Error', errorMessage, 'OK', function (btn) {
                    if (btn == 'ok') {
                        return;
                    }
                }, null, null, null, true);
            } else if (list.length > 0) {
                var isHasUnsavedData = false;
                isHasUnsavedData = me.isHasUnsavedData(null,null,null);
                if (isHasUnsavedData && me.isTimecardAvailable != 0) {
                    me.isCloseTimecardScreen = true;
                    me.ErrorWindow('Warning', 'Modifying batch defaults will regenerate timecards, do you want to continue?', 'YES', function (btn) {
                        if (btn == 'ok') {
                            me.showProgressWindow('Saving, Please wait', 'Saving Batch Default Details...');
                            Ext.Ajax.request({
                                url: 'batchController/saveOrUpdateBatchDefaultDetail',
                                timeout: 360000,
                                method: 'POST',
                                jsonData: list,
                                success: function (response, opts) {
                                    var data = Ext.decode(response.responseText);
                                    var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
                                    for (var i = 1; i < 11; i++) {
                                        me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                                        me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                                        me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                                        me.lookupReference('amt'.concat(i)).setValue(false);
                                        i > 5 ? me.lookupReference('payUnits'.concat(i)).hide() : me.lookupReference('payUnits'.concat(i)).show();
                                    }
                                    // assign 0th element to batchGrossDefaultsDto
                                    if (data[0].timecardPaidGrossHeaderDtos != null && data[0].timecardPaidGrossHeaderDtos.length > 0) {
                                        var timecardPaidGrossHeaderDtos = data[0].timecardPaidGrossHeaderDtos;
                                        me.sendAjaxRequestForCheckForExistingTimecards('batchController/updatePaidGrossForTimecards', timecardPaidGrossHeaderDtos);
                                    }
                                    Ext.MessageBox.hide();
                                    me.loadbatchdefaultsData(data);
                                }, failure: function (response) {
                                    Ext.MessageBox.hide();
                                    if (response.responseText) {
                                        Ext.Msg.alert('Error', response.responseText);
                                    }
                                }

                            });
                        }
                    }, null, null, null, false);
                } else {
                    me.showProgressWindow('Saving, Please wait', 'Saving Batch Default Details...');
                    Ext.Ajax.request({
                        url: 'batchController/saveOrUpdateBatchDefaultDetail',
                        timeout: 360000,
                        method: 'POST',
                        jsonData: list,
                        success: function (response, opts) {
                            var data = Ext.decode(response.responseText);
                            var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
                            for (var i = 1; i < 11; i++) {
                                me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                                me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                                me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                                me.lookupReference('amt'.concat(i)).setValue(false);
                                i > 5 ? me.lookupReference('payUnits'.concat(i)).hide() : me.lookupReference('payUnits'.concat(i)).show();
                            }
                            // assign 0th element to batchGrossDefaultsDto
                            if (data[0].timecardPaidGrossHeaderDtos != null && data[0].timecardPaidGrossHeaderDtos.length > 0) {
                                var timecardPaidGrossHeaderDtos = data[0].timecardPaidGrossHeaderDtos;
                                me.sendAjaxRequestForCheckForExistingTimecards('batchController/updatePaidGrossForTimecards', timecardPaidGrossHeaderDtos);
                            }
                            Ext.MessageBox.hide();
                            me.loadbatchdefaultsData(data);
                        }, failure: function (response) {
                            Ext.MessageBox.hide();
                            if (response.responseText) {
                                Ext.Msg.alert('Error', response.responseText);
                            }
                        }
                    });
                }
            }
        } else {
            me.ErrorWindow('Error', 'Please enter Batch Start Date and Batch End Date', 'OK', function (btn) {
                if (btn == 'ok') {
                    return;
                }
            }, null, null, null, true);
        }

    },

    onAddPayType: function () {
        var me = this;
        switch (me.addCount) {
            case 0:
                me.lookupReference('payUnits6').show();
                me.lookupReference('removePayType').enable();
                me.addCount++;
                break;
            case 1:
                me.lookupReference('payUnits7').show();
                me.addCount++;
                break;
            case 2:
                me.lookupReference('payUnits8').show();
                me.addCount++;
                break;
            case 3:
                me.lookupReference('payUnits9').show();
                me.addCount++;
                break;
            case 4:
                me.lookupReference('payUnits10').show();
                me.lookupReference('addPayType').disable();
                me.addCount++;
                break;
            default:

                break;

        }
    },
    onRemovePayType: function () {
        var me = this;
        switch (me.addCount) {
            case 1:
                me.lookupReference('payUnits6').hide();
                me.lookupReference('removePayType').disable();
                me.addCount--;
                break;
            case 2:
                me.lookupReference('payUnits7').hide();
                me.addCount--;
                break;
            case 3:
                me.lookupReference('payUnits8').hide();
                me.addCount--;
                break;
            case 4:
                me.lookupReference('payUnits9').hide();
                me.addCount--;
                break;
            case 5:
                me.lookupReference('payUnits10').hide();
                me.lookupReference('addPayType').enable();
                me.addCount--;
                break;
            default:
                break;
        }
    },
    loadBatchDefaultGrid: function () {
        var me = this;
        var startDate = me.lookupReference('startDate').getValue();
        var endDate = me.lookupReference('endDate').getValue();
        var workStartDate = startDate;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
        var isExcludeWeekends = me.lookupReference('isExcludeWeekends').getValue();
        var diff = Ext.Date.diff(startDate, endDate, 'd');
        if (isCombined) {
            gridData.removeAll();
            if (diff != 0) {
                if (isExcludeWeekends) {
                    for (var i = 0; i < diff; i++) {
                        if (![0, 6].includes(new Date(workStartDate).getDay())) {
                            var workToBeStartedOn = workStartDate;
                            break;
                        } else {
                            workStartDate = Ext.Date.add(workStartDate, Ext.Date.DAY, 1);
                        }
                    }
                    for (var i = diff; i >= 0; i--) {
                        if (![0, 6].includes(new Date(endDate).getDay())) {
                            var workToBeEndedOn = endDate;
                            break;
                        } else {
                            endDate = Ext.Date.add(endDate, Ext.Date.DAY, -1);
                        }
                    }
                    if (workToBeStartedOn != undefined && workToBeEndedOn != undefined) {
                        me.addBatchRecord(workToBeStartedOn, workToBeEndedOn);
                    }
                } else {
                    me.addBatchRecord(workStartDate, endDate);
                }
            }else{
                    me.addBatchRecord(workStartDate, endDate);
            }
            me.lookupReference('batchdefaultsave').enable();
        } else {
            for(var i=0;i<gridData.items.length;i++){
                if(gridData.items[i].data.workStartDate != "" && gridData.items[i].data.workStartDate != gridData.items[i].data.workEndDate){
                    gridData.removeAt(i);
                }
            }
            if(gridData.length>0 && gridData.items[0].data.workStartDate !=""){
                /*  for(var i=0;i<gridData.length;i++){
                      if(gridData.items[i].data.workStartDate != "" && gridData.items[i].data.workStartDate != gridData.items[i].data.workEndDate){
                          gridData.removeAt(i);
                      }
                  }*/
                var batchdates = [];
                for(var i=0;i<gridData.items.length;i++){
                    batchdates.push(Ext.util.Format.date(gridData.items[i].data.workStartDate,'m/d/Y'));
                }
                var newDates =[];
                for(var i=0;i<=diff;i++){
                    newDates.push( Ext.util.Format.date(workStartDate,'m/d/Y'));
                    workStartDate = Ext.Date.add(workStartDate, Ext.Date.DAY, 1);
                }
                var dateToBeAdded = [];
                //   newDates.filter(x => !batchdates.includes(x));
                for(var i=0;i<newDates.length;i++){
                    if(!batchdates.includes(newDates[i])){
                        if(!isExcludeWeekends  || ![0, 6].includes(new Date(newDates[i]).getDay())){
                            dateToBeAdded.push(newDates[i]);
                        }
                    }
                }
                var datesToBeRemoved = [];
                //batchdates.filter(x => !newDates.includes(x));
                for(var i=0;i<batchdates.length;i++){
                    if(!newDates.includes(batchdates[i]) ){
                        datesToBeRemoved.push(batchdates[i]);
                    }else if(isExcludeWeekends && [0, 6].includes(new Date(batchdates[i]).getDay())){
                        datesToBeRemoved.push(batchdates[i]);
                    }
                }
                //   var datesToBeKept = newDates.filter(x => batchdates.includes(x));
                for(var i=0;i<datesToBeRemoved.length;i++){
                    var index = batchdates.indexOf(datesToBeRemoved[i]);
                    gridData.removeAt(index);
                    Ext.Array.removeAt(batchdates, index);
                }
                for(var i=0;i<dateToBeAdded.length;i++){
                    me.addBatchRecord(dateToBeAdded[i], dateToBeAdded[i]);
                }
            }else {
                gridData.removeAll();
                for (var i = 0; i <= diff; i++) {
                    if (!isExcludeWeekends || ![0, 6].includes(new Date(workStartDate).getDay())) {
                        me.addBatchRecord(workStartDate, workStartDate);
                    }
                    workStartDate = Ext.Date.add(workStartDate, Ext.Date.DAY, 1);
                }
            }
        }
        me.lookupReference('batchdefaultsave').enable()
    },
    addBatchRecord: function (workStartDate, endDate) {
        var me = this;
        var gridStore = me.lookupReference('batchDefualtsFGrid').getStore();
        var record = Ext.create('CapsPay.model.project.BatchGrossDefaults', {
            workStartDate: workStartDate,
            workEndDate: endDate,
            workLocation: null
        });
        gridStore.add(record);
    },
    onEndDateChange: function (field, newValue, oldValue, eOpts) {
        var me = this;
        if(field.picker == undefined || !field.picker.isVisible()) {
            if (me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && Ext.isDate(me.lookupReference('endDate').getValue()) && Ext.isDate(me.lookupReference('startDate').getValue())) {
                me.dateValidations(field, newValue, oldValue);
            }else{
                if(!Ext.isDate(me.lookupReference('endDate').getValue()) ){
                    me.lookupReference('endDate').setValue(null);
                    //me.lookupReference('endDate').focus();
                } else if(!Ext.isDate(me.lookupReference('startDate').getValue())){
                    me.lookupReference('startDate').setValue(null);
                    // me.lookupReference('startDate').focus();
                }
            }
        }
    },
    onHeaderDateChange: function (field, newValue, oldValue, eOpts) {
        var me = this;
        if (me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && !me.isSave) {
            me.dateValidations(field, newValue, oldValue);
        }
    },
    onCombineToOneLine: function (field, newValue, oldValue, eOpts) {
        var me = this;
        var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
        if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && !me.isSave){
            me.dateValidations(field, newValue, oldValue);
        }
    },
    onExcludeWeekends: function (field, newValue, oldValue, eOpts) {
        var me = this;
        if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && !me.isSave){
            me.dateValidations(field, newValue, oldValue);
        }
    },
    onBatchDefaultsAfterRender: function () {
        var me = this;
        this.getView().center();
        var selectedRecord = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data;
        me.batchId = selectedRecord.batchId;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        me.lookupReference('startDate').setValue(selectedRecord.workStartDate);
        me.lookupReference('endDate').setValue(selectedRecord.workEndDate);
        me.lookupReference('isExcludeWeekends').setValue(selectedRecord.isExcludeWeekends);
        me.lookupReference('isCombinedToOneLine').setValue(selectedRecord.isCombinedToOneLine);
        selectedRecord.isCombinedToOneLine ? me.lookupReference('Duplicate').enable() : me.lookupReference('CopyDown').enable();
        me.lookupReference('removePayType').disable();
        me.lookupReference('removeRow').disable();
        me.lookupReference('Duplicate').disable();
        me.lookupReference('CopyDown').disable();
        me.lookupReference('delete').disable();
        var projectStore = me.getStore('projectLocationList');
        projectStore.getProxy().setExtraParams({
            'projectId' : Helper._projectId,
            'isExternalUser' : 0
        });
        projectStore.load(function (records, operation, success) {
            if (success) {
                var homeState = Ext.create('CapsPay.model.project.ProjectLocations',{
                    projectLocationId: 0,
                    locationCode: 'HOME STATE',
                });
                projectStore.insert(projectStore.length, homeState);
                var blank = Ext.create('CapsPay.model.project.ProjectLocations',{
                    projectLocationId: -1,
                    locationCode: '',
                });
                projectStore.insert(projectStore.length, blank);
            }

        });
        me.loadBatchDefaults(selectedRecord.batchId);
        //me.lookupReference('endDate').focus();

        var keyMap = new Ext.util.KeyMap({
            target: window,
            binding: [{
                key: 'c',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if(me.lookupReference('CopyDown') && !me.lookupReference('CopyDown').isDisabled()){
                        me.onCopyDown();
                    }
                }
            }, {
                key: 'd',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if (me.lookupReference('Duplicate') && !me.lookupReference('Duplicate').isDisabled()) {
                        me.onDuplicate();
                    }
                }
            },{
                key: 's',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if(me.lookupReference('batchdefaultsave') ){
                        me.onBatchDefaultsSave();
                    }
                }
            },{
                key: 'r',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if(me.lookupReference('refresh') ){
                        me.onRefresh();
                    }
                }
            },{
                key: 8, // Backspace
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if (me.lookupReference('clear')) {
                        me.onClear();
                    }
                }
            },{
                key: 8, // Delete key
                ctrl: true,
                alt: false,
                fn: function (keyCode, e) {
                    if (me.lookupReference('delete') && !me.lookupReference('delete').isDisabled()) {
                        me.onDelete();
                    }
                }
            },{
                key: 'w',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if(me.lookupReference('addRow')  &&!me.lookupReference('addRow').isDisabled()){
                        me.onAddRow();
                    }
                }
            },{
                key: 'w',
                ctrl: true,
                alt: true,
                fn: function (keyCode, e) {
                    if(me.lookupReference('removeRow') && !me.lookupReference('removeRow').isDisabled()){
                        me.onRemoveRow();
                    }
                }
            },{
                key: 'p',
                alt: true,
                ctrl: false,
                fn: function (keyCode, e) {
                    if(me.lookupReference('addPayType')  && !me.lookupReference('addPayType').isDisabled()){
                        me.onAddPayType();
                    }
                }
            },{
                key: 'p',
                alt: true,
                ctrl: true,
                fn: function (keyCode, e) {
                    if(me.lookupReference('removePayType')  && !me.lookupReference('removePayType').isDisabled()){
                        me.onRemovePayType();
                    }
                }
            }]
        });
    },
    onStartDateChange: function (field,newValue,oldValue,eOpts){
        var me = this;
        if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined){
            me.dateValidations(field, newValue, oldValue);
        }
    },
    dateValidations: function (field,newValue,oldValue) {
        var me = this;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined && me.lookupReference('startDate').getValue() != "" && me.lookupReference('endDate').getValue() != ""){
            if (!Ext.isEmpty(me.lookupReference('endDate').getValue()) && !Ext.isEmpty(me.lookupReference('startDate').getValue())) {
                var dateList = [{
                    workStartDate: me.lookupReference('startDate').getValue(),
                    workEndDate: me.lookupReference('endDate').getValue(),
                }];

                var result = me.validateDates(dateList);
                if (!Ext.isEmpty(result) && !result.isValid) {
                    Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
                    return;
                }
            }
            var startDate = me.lookupReference('startDate');
            var maxDate = new Date();
            var minDate = new Date();
            minDate.setDate(minDate.getDate() - 180);
            maxDate.setDate(maxDate.getDate() + 180);

            if (minDate > startDate.getValue() || startDate.getValue() > maxDate) {
                me.ErrorWindow('Error', 'Start Date should be within 6 months range','OK',function(btn){
                    if(btn == 'ok'){
                        return;
                    }
                },field,newValue,oldValue,true);
            }else if(me.lookupReference('endDate').getValue() < startDate.getValue()){
                me.ErrorWindow('Error', 'End Date should be greater than  or equal to Start Date','OK',function(btn){
                    if(btn == 'ok'){
                        return;
                    }
                },field,newValue,oldValue,true);
            }else if(Ext.Date.diff(startDate.getValue(),me.lookupReference('endDate').getValue(),'d') > 540){ //18 months range
                me.ErrorWindow('Error', 'Difference between start date and end date can not be more than 18 months','OK',function(btn){
                    if(btn == 'ok'){
                        return;
                    }
                },field,newValue,oldValue,true);
            }else{
                me.loadBatchDefaultGrid();
            }
        }else{
            me.ErrorWindow('Error', 'Please enter Start Date and End Date','OK',function(btn){
                if(btn == 'ok'){
                    return;
                }
            },field,newValue,oldValue,true);
        }
    },
    onDuplicate: function () {
        var me = this;
        if(me.lookupReference('isCombinedToOneLine').getValue()) {
            var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection()[0];
            if (selectedRecord != undefined && me.lookupReference('batchDefualtsFGrid').getSelection().length == 1) {
                var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
                var index = gridData.length;
                gridData.insert(index, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
                gridData.getAt(index).set('workStartDate', selectedRecord.get('workStartDate'));
                gridData.getAt(index).set('workEndDate', selectedRecord.get('workEndDate'));
                gridData.getAt(index).set('projectLocationId', selectedRecord.get('projectLocationId'));
                gridData.getAt(index).set('locationCode', selectedRecord.get('locationCode'));
                for (var i = 1; i < 11; i++) {
                    if (me.lookupReference('payTypeDescription'.concat(i)).getValue() != undefined && me.lookupReference('payTypeDescription'.concat(i)).getValue() != '') {
                        gridData.getAt(index).set('payUnits'.concat(i), selectedRecord.get('payUnits'.concat(i)));
                    }
                }
            }
        }
    },
    onCopyDown: function () {
        var me = this;
        var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection()[0];
        if(selectedRecord != undefined  &&  me.lookupReference('batchDefualtsFGrid').getSelection().length ==1 ) {
            var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
            var index = gridData.indexOf(selectedRecord.data) + 1;
            for (var i = index; i < gridData.length; i++) {
                for (var j = 1; j < 11; j++) {
                    gridData.getAt(i).set('payUnits'.concat(j), selectedRecord.get('payUnits'.concat(j)));
                }
                gridData.getAt(i).set('projectLocationId', selectedRecord.get('projectLocationId'));
                gridData.getAt(i).set('locationCode', selectedRecord.get('locationCode'));
            }
        }
    },

    onBeforeClose : function () {
        var me = this;
        me.view = me.getView();
        if(!me.isClose) {
            var isHasUnsavedData = me.isHasUnsavedData(null,null,null);
            if (isHasUnsavedData) {
                me.ErrorWindow('Warning', 'You have unsaved data. Do you want to close?', 'YES', function (btn) {
                    if (btn == 'ok') {
                        me.lookupReference('batchDefualtsFGrid').getStore().data.removeAll();
                        me.lookupReference('startDate').setValue(null);
                        me.lookupReference('endDate').setValue(null);
                        me.lookupReference('isCombinedToOneLine').setValue(false);
                        me.lookupReference('isExcludeWeekends').setValue(false);
                        Ext.ComponentQuery.query('project-batches')[0].getController().onClearBtnClick(me.isCloseTimecardScreen);
                        Ext.ComponentQuery.query('project-batches')[0].getController().lookupReference('batchesDefaultBtn').disable();
                        me.isClose = true;
                        me.view.close();
                    } else {
                        return false;
                    }
                }, null, null, null, false);
                return false;
            }
            me.lookupReference('batchDefualtsFGrid').getStore().data.removeAll();
            me.lookupReference('startDate').setValue(null);
            me.lookupReference('endDate').setValue(null);
            me.lookupReference('isCombinedToOneLine').setValue(false);
            me.lookupReference('isExcludeWeekends').setValue(false);
            Ext.ComponentQuery.query('project-batches')[0].getController().onClearBtnClick(me.isCloseTimecardScreen);
            Ext.ComponentQuery.query('project-batches')[0].getController().lookupReference('batchesDefaultBtn').disable();
        }
    },
    isHasUnsavedData: function (field,newValue, oldValue) {
        var me = this;
        var isHasUnsavedData = false;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        var ExcludeWeekends = field != null && field.reference == 'isExcludeWeekends' ? oldValue : me.lookupReference('isExcludeWeekends').getValue();
        var CombinedToOneLine = field != null && field.reference == 'isCombinedToOneLine' ? oldValue : me.lookupReference('isCombinedToOneLine').getValue();

        if ( !(gridData.length == 0 && me.records.length == 0)) {
            if (gridData.length != me.records.length) {
                isHasUnsavedData = true;
                return isHasUnsavedData;
            } else if(field == null && ( ExcludeWeekends != me.isExcludeWeekends || CombinedToOneLine != me.isCombinedToOneLine || Ext.util.Format.date(me.lookupReference('startDate').getValue() , 'm/d/Y') != me.records[0].data.startDate
                || Ext.util.Format.date(me.lookupReference('endDate').getValue(), 'm/d/Y') != me.records[0].data.endDate)){
                isHasUnsavedData = true;
                return isHasUnsavedData;
            } else {
                var payTypes = [];
                var isAmountList = [];
                for (var i = 1; i < 11; i++) {
                    if (me.lookupReference('payTypeTxtField'.concat(i)).getValue() != "") {
                        payTypes.push(me.lookupReference('payTypeTxtField'.concat(i)).getValue());
                        isAmountList.push(me.lookupReference('amt'.concat(i)).getValue());
                    }
                }
                if (payTypes.length == me.payTypes.length) {
                    for (var i = 0; i < payTypes.length; i++) {
                        if (payTypes[i] != me.payTypes[i] || isAmountList[i] != me.isAmountList[i]) {
                            isHasUnsavedData = true;
                            return isHasUnsavedData;
                            break;
                        }
                    }
                    for (var i = 0; i < gridData.length; i++) {
                        me.records[i].data.id = gridData.getAt(i).data.id;
                        if (!Ext.Object.equals(gridData.getAt(i).data, me.records[i].data)) {
                            isHasUnsavedData = true;
                            return isHasUnsavedData;
                            break;
                        }
                    }
                } else {
                    isHasUnsavedData = true;
                    return isHasUnsavedData;
                }
            }
        }
        return isHasUnsavedData;
    },
    onClear : function (){
        var me = this;
        var batchDefaultStore = me.lookupReference('batchDefualtsFGrid').getStore();
        //	me.lookupReference('startDate').setValue(null);
        me.lookupReference('endDate').setValue(null);
        me.lookupReference('isCombinedToOneLine').setValue(false);
        me.lookupReference('isExcludeWeekends').setValue(false);
        batchDefaultStore.removeAll();
        for(var i=1;i<11;i++){
            me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
            me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
            me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
            me.lookupReference('amt'.concat(i)).setValue(null);
        }
        for(var i=0;i<5;i++){
            batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
        }
        me.lookupReference('removeRow').disable();
        //me.lookupReference('batchdefaultsave').disable();
    },
    onEnterClick : function (field, e) {
        var me = this;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
            gridData.insert(gridData.length, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
        }
    },
    loadBatchDefaults: function (batchId) {
        var me = this;
        //  me.showProgressWin('Loading, please wait...', 'Loading...')
        var batchGrossListStore = me.getStore('gridrecordlist');
        var paramsObject = {
            'batchId': batchId
        }
        Ext.Ajax.request({
            url: 'batchController/getBatchGrossDefaultList',
            timeout: 36000,
            method: 'GET',
            params: paramsObject,
            success: function (conn, response, options, eOpts) {
                var data = Ext.decode(conn.responseText);
                var batchDefaultGrid = me.lookupReference('batchDefualtsFGrid');
                var batchDefaultStore = batchDefaultGrid.getStore();
                if (data.length > 0) {
                    if(new Date(data[0].batchWorkStartDate) > new Date(data[0].batchWorkEndDate)){
                        me.ErrorWindow('Error', 'Start date cannot be later than the end date', 'OK', function (btn) {
                            if (btn == 'ok') {
                                batchDefaultStore.removeAll();
                                me.isSave = true;
                                me.lookupReference('isCombinedToOneLine').setValue(data[0].isCombineToOneLine == 1 ? true : false);
                                me.lookupReference('isExcludeWeekends').setValue(data[0].isExcludeWeekends == null ? false : data[0].isExcludeWeekends == 1 ? true: false);
                                me.lookupReference('startDate').setValue(data[0].batchWorkStartDate);
                                me.lookupReference('endDate').setValue(data[0].batchWorkEndDate);
                                if( data[0].updatedOn != undefined && data[0].updatedUserName != undefined && data[0].updatedOn != null && data[0].updatedUserName != null ){
                                    me.lookupReference('updateDatetime').setValue(Ext.Date.format(new Date(data[0].updatedOn), 'Y-m-d H:i:s'));
                                    me.lookupReference('lastUpdatedBy').setValue(data[0].updatedUserName);
                                }
                                for(var i=1;i<11;i++){
                                    me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                                    me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                                    me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                                    me.lookupReference('amt'.concat(i)).setValue(null);
                                }
                                for (var i = 0; i < 5; i++) {
                                    batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
                                }
                                projectLocationStore = me.getStore('projectLocationList');
                                var homeState = Ext.create('CapsPay.model.project.ProjectLocations',{
                                    projectLocationId: 0,
                                    locationCode: 'HOME STATE',
                                });
                                projectLocationStore.insert(projectLocationStore.length, homeState);
                                var blank = Ext.create('CapsPay.model.project.ProjectLocations',{
                                    projectLocationId: -1,
                                    locationCode: '',
                                });
                                projectLocationStore.insert(projectLocationStore.length, blank);
                                me.lookupReference('batchdefaultsave').enable();
                                return;
                            }
                        }, null, null, null, true);
                        return;
                    }else{
                        me.loadbatchdefaultsData(data);
                    }
                }else if (batchDefaultStore.data.length !== 5) {
                    batchDefaultStore.removeAll();
                    for(var i=1;i<11;i++){
                        me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                        me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                        me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                        me.lookupReference('amt'.concat(i)).setValue(null);
                    }
                    for (var i = 0; i < 5; i++) {
                        batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
                    }
                    projectLocationStore = me.getStore('projectLocationList');
                    var homeState = Ext.create('CapsPay.model.project.ProjectLocations',{
                        projectLocationId: 0,
                        locationCode: 'HOME STATE',
                    });
                    projectLocationStore.insert(projectLocationStore.length, homeState);
                    var blank = Ext.create('CapsPay.model.project.ProjectLocations',{
                        projectLocationId: -1,
                        locationCode: '',
                    });
                    projectLocationStore.insert(projectLocationStore.length, blank);
                    me.lookupReference('batchdefaultsave').enable();
                }
            },
            failure: function (response) {
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });

        Ext.Ajax.request({
            url: 'batchController/getIsTimecardsAvailable',
            timeout: 36000,
            method: 'POST',
            params: paramsObject,
            success: function (conn, response, options, eOpts) {
                me.isTimecardAvailable = Ext.decode(conn.responseText);
            },
            failure: function (response) {
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });

    },
    onRefresh: function () {
        var me = this;
        me.lookupReference('batchDefualtsFGrid').getStore().data.removeAll();
        for(var i=1;i<11;i++){
            me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
            me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
            me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
            me.lookupReference('amt'.concat(i)).setValue(null);
            i > 5 ?me.lookupReference('payUnits'.concat(i)).hide():me.lookupReference('payUnits'.concat(i)).show();
        }
        var selectedRecord = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data;
        me.loadBatchDefaults(selectedRecord.batchId);
    },
    onAddRow: function () {
        var me = this;
        var grid = me.lookupReference('batchDefualtsFGrid');
        var store = grid.getStore();
        grid.getStore().sorters.clear();
        var newRecord = Ext.create('CapsPay.model.project.BatchGrossDefaults');
        store.add(newRecord);
        me.lookupReference('batchdefaultsave').enable();
    },


    onBatchDefaultsGridRecordSelect: function (view, record, item, index, e, eOpts) {
        var me = this;
        var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
        me.lookupReference('removeRow').enable();
        if (selectedRecord.length == 1) {
            var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
            me.lookupReference('Duplicate').setDisabled(!isCombined);
            me.lookupReference('CopyDown').setDisabled(isCombined);
            me.lookupReference('delete').enable();

        }else if(selectedRecord.length ==0){
            me.lookupReference('removeRow').disable();
            me.lookupReference('CopyDown').disable();
            me.lookupReference('Duplicate').disable();
            me.lookupReference('delete').disable();
        }else{
            me.lookupReference('removeRow').enable();
            me.lookupReference('CopyDown').disable();
            me.lookupReference('Duplicate').disable();
            me.lookupReference('delete').enable();
        }
    },
    onRemoveRow: function () {
        var me = this;
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
        if(gridData.length == selectedRecord.length){
            gridData.removeAll();
        }
        for(var i=0;i<selectedRecord.length;i++){
            var index = gridData.indexOf(selectedRecord[i].data);
            gridData.removeAt(index);
        }
        if(gridData.length == 0 ){
            me.lookupReference('removeRow').disable();
            me.lookupReference('batchdefaultsave').disable();
        }
    },
    loadbatchdefaultsData: function (data) {
        var me = this;
        me.dbData = data;
        projectLocationStore = me.getStore('projectLocationList');
        var homeState = Ext.create('CapsPay.model.project.ProjectLocations',{
            projectLocationId: 0,
            locationCode: 'HOME STATE',
        });
        projectLocationStore.insert(projectLocationStore.length, homeState);
        var blank = Ext.create('CapsPay.model.project.ProjectLocations',{
            projectLocationId: -1,
            locationCode: '',
        });
        projectLocationStore.insert(projectLocationStore.length, blank);
        me.isSave = true;
        me.showProgressWindow('Loading, please wait...', 'Loading...');
        me.lookupReference('isCombinedToOneLine').setValue(data[0].isCombineToOneLine == 1 ? true : false);
        me.lookupReference('isExcludeWeekends').setValue(data[0].isExcludeWeekends == null ? false : data[0].isExcludeWeekends == 1 ? true: false);
        me.lookupReference('startDate').setValue(data[0].batchWorkStartDate);
        me.lookupReference('endDate').setValue(data[0].batchWorkEndDate);
        if( data[0].updatedOn != undefined && data[0].updatedUserName != undefined && data[0].updatedOn != null && data[0].updatedUserName != null ){
            me.lookupReference('updateDatetime').setValue(Ext.Date.format(new Date(data[0].updatedOn), 'Y-m-d H:i:s'));
            me.lookupReference('lastUpdatedBy').setValue(data[0].updatedUserName);
        }
        var batchDefaultStore = me.lookupReference('batchDefualtsFGrid').getStore();
        batchDefaultStore.removeAll();
        batchDefaultStore.sorters.clear();

        me.paymentTypes = [];
        var list = [];
        var columns = [];
        for (var i = 0; i < data.length; i++) {
            list.push(data[i].identifier);
            me.paymentTypes.push(data[i].payType);
            columns.push(data[i].columnIdentifier);
        }
        list = Ext.Array.unique(list);
        columns = Ext.Array.unique(columns);
        //  columns.sort();
        me.paymentTypes = Ext.Array.unique(me.paymentTypes);
        for(var i=0;i<columns.length;i++) {
            if (me.lookupReference('payTypeTxtField'.concat(i + 1)).getValue() == "") {
                for (var j = 0; j < data.length; j++) {
                    if (data[j].columnIdentifier == columns[i]) {
                        me.lookupReference('payTypeTxtField'.concat(i + 1)).setValue(data[j].payType);
                        me.lookupReference('payTypeDescription'.concat(i + 1)).setValue(data[j].payDescription);
                        me.lookupReference('payTypeIdTxtField'.concat(i + 1)).setValue(data[j].paymentTypeId);
                        me.lookupReference('amt'.concat(i + 1)).setValue(data[j].amount != 0 ? true : false);
                        if(i > 4){
                            me.lookupReference('payUnits'.concat(i + 1)).show();
                        }
                        break;
                    }
                }
            }
        }
        list.forEach(function (item, i) {
            var record = Ext.create('CapsPay.model.project.BatchGrossDefaults');
            record.commit();
            batchDefaultStore.add(record);
        });
        for(var i=0;i<data.length;i++){
            for(var j=0;j<list.length;j++){
                if(data[i].identifier == list[j]){
                    batchDefaultStore.data.getAt(j).set('identifier', data[i].identifier);
                    batchDefaultStore.data.getAt(j).set('workStartDate', data[i].workStartDate);
                    batchDefaultStore.data.getAt(j).set('workEndDate', data[i].workEndDate);
                    if(data[i].isHomeState == 0){
                        batchDefaultStore.data.getAt(j).set('projectLocationId',  data[i].projectLocationId );
                        batchDefaultStore.data.getAt(j).set('locationCode', data[i].locationCode);
                    }else{
                        batchDefaultStore.data.getAt(j).set('projectLocationId', 0);
                        batchDefaultStore.data.getAt(j).set('locationCode', 'HOME STATE');
                    }
                    batchDefaultStore.data.getAt(j).set('batchId', data[i].batchId);
                    batchDefaultStore.data.getAt(j).set('paymentTypeId', data[i].paymentTypeId);
                    for (var k = 1; k < 11; k++) {
                        if (data[i].payType == me.lookupReference('payTypeTxtField'.concat(k)).getValue()) {
                            if(batchDefaultStore.data.getAt(j).get('payUnits'.concat(k)) == 0 || batchDefaultStore.data.getAt(j).get('payUnits'.concat(k)) == data[i].units){
                                batchDefaultStore.data.getAt(j).set('payUnits'.concat(k), data[i].units != 0 ? data[i].units : data[i].amount);
                                me.lookupReference('amt'.concat(k)).setValue(data[i].amount != 0 ? true : false);
                                if(me.lookupReference('payTypeTxtField'.concat(k)).isHidden()){
                                    me.lookupReference('payUnits1'.concat(k)).show();
                                }
                                break;
                            }
                        }
                    }
                }
            }
        }
        me.isCombinedToOneLine = me.lookupReference('isCombinedToOneLine').getValue();
        me.isExcludeWeekends = me.lookupReference('isExcludeWeekends').getValue();
        var modifiedRecords = me.lookupReference('batchDefualtsFGrid').getStore().getModifiedRecords();
        me.records = [];
        me.payTypes = [];
        me.isAmountList = [];
        for(var i=1;i<11;i++){
            if(me.lookupReference('payTypeTxtField'.concat(i)).getValue() != ""){
                me.payTypes.push(me.lookupReference('payTypeTxtField'.concat(i)).getValue());
                me.isAmountList.push(me.lookupReference('amt'.concat(i)).getValue());
            }
        }
        for(var i=0;i<modifiedRecords.length; i++){
            var record = Ext.create('CapsPay.model.project.BatchGrossDefaults',{})
            modifiedRecords[i].set('startDate', data[0].batchWorkStartDate);
            modifiedRecords[i].set('endDate', data[0].batchWorkEndDate);
            Ext.apply(record.data, modifiedRecords[i].data);
            me.records.push(record);
        }
        me.isSave = false;
        Ext.MessageBox.hide();
        me.lookupReference('batchdefaultsave').enable();
    },
    onDelete: function () {
        var me = this;
        var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
        me.showProgressWindow('Deleting, please wait...', 'Deleting...');
        var recordsToBeDeleted = [];
        for(var i=0;i<selectedRecord.length;i++){
            if(selectedRecord[i].data.identifier !=0 && selectedRecord[i].data.workStartDate != "" && selectedRecord[i].data.workEndDate != "" ) {
                var deleteRecord = {};
                deleteRecord.batchId = me.batchId;
                deleteRecord.identifier = selectedRecord[i].data.identifier;
                deleteRecord.updatedBy = Helper.getLoginUserId();
                deleteRecord.updatedUserName = Helper.getLoginData().userId;
                deleteRecord.updatedOn = new Date();
                deleteRecord.isDeleteAll = (selectedRecord.length == me.lookupReference('batchDefualtsFGrid').getStore().data.length ? 1 : 0);
                recordsToBeDeleted.push(deleteRecord);
            }
        }if(recordsToBeDeleted.length !=0){
            Ext.Ajax.request({
                url: 'batchController/deleteBatchDefaultDetail',
                timeout: 36000,
                method: 'POST',
                jsonData: recordsToBeDeleted,
                success: function (response, opts) {
                    var data = Ext.decode(response.responseText);
                    var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
                    data[0].updatedOn != undefined ?  me.lookupReference('updateDatetime').setValue(Ext.Date.format(new Date(data[0].updatedOn),'Y-m-d H:i:s')) : me.lookupReference('updateDatetime').setValue('');
                    data[0].updatedUserName != undefined ? me.lookupReference('lastUpdatedBy').setValue(data[0].updatedUserName) : me.lookupReference('lastUpdatedBy').setValue('');
                    var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
                    if(selectedRecord.length == me.lookupReference('batchDefualtsFGrid').getStore().data.length){
                        gridData.removeAll();
                        me.lookupReference('batchdefaultsave').disable();
                        for(var i=1;i<11;i++){
                            me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
                            me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
                            me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
                            me.lookupReference('amt'.concat(i)).setValue(null);
                        }
                        me.dbData = [];
                        me.records = [];
                        me.lookupReference('endDate').setValue(null);
                        me.lookupReference('isCombinedToOneLine').setValue(false);
                        me.lookupReference('isExcludeWeekends').setValue(false);
                        var selectedBatchRecord = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0];
                        selectedBatchRecord.set('workEndDate', '');
                        selectedBatchRecord.set('isCombineToOneLine', 0);
                        selectedBatchRecord.set('isExcludeWeekends', 0);
                    }else{
                        for(var i=0;i<selectedRecord.length;i++){
                            for(var j=0;j<me.dbData.length;j++){
                                if(me.dbData[j].identifier == selectedRecord[i].data.identifier){
                                    me.dbData.splice(j,1);
                                    break;
                                }
                            }
                            var index = gridData.indexOf(selectedRecord[i].data);
                            gridData.removeAt(index);
                        }
                    }
                    Ext.MessageBox.hide();
                }, failure: function (response) {
                    Ext.MessageBox.hide();
                    if (response.responseText) {
                        Ext.Msg.alert('Error', response.responseText);
                    }
                }
            });
        }else{
            for(var i=0;i<selectedRecord.length;i++){
                var index = me.lookupReference('batchDefualtsFGrid').getStore().data.indexOf(selectedRecord[i].data);
                if(index != -1){
                    me.lookupReference('batchDefualtsFGrid').getStore().data.removeAt(index);
                }
            }
            Ext.MessageBox.hide();
        }
    },
    enableDisableAllFields: function (enable) {
        var me = this;
        var form = me.lookupReference('batchDefaultsForm');
        form.getForm().getFields().each(function (field) {
            field.setReadOnly(!enable);
        });
        me.lookupReference('save').setDisabled(!enable);
        me.lookupReference('refresh').setDisabled(!enable);
        me.lookupReference('clear').setDisabled(!enable);
        me.lookupReference('addRow').setDisabled(!enable);
        me.lookupReference('removeRow').setDisabled(!enable);
        me.lookupReference('Duplicate').setDisabled(!enable);
        me.lookupReference('CopyDown').setDisabled(!enable);
        me.lookupReference('delete').setDisabled(!enable);
    },
    ErrorWindow: function (title, message,buttonText, callback,field,newValue,oldValue,hideCancel) {
        var me = this;
        if(me.errorWindow == null) {
            var errorWindow = Ext.create('Ext.window.Window', {
                title: title,
                width: 300,
                height: 120,
                modal: true,
                closable: false,
                resizable: false,
                alwaysOnTop: true,
                items: [{
                    xtype: 'container',
                    padding: 10,
                    html: message
                }],
                buttons: [{
                    text: buttonText ? buttonText : 'OK',
                    handler: function () {
                        if (hideCancel && field != null && field != undefined) {
                            field.setValue(oldValue);
                        }
                        errorWindow.close();
                        if (callback) {
                            callback('ok', errorWindow);
                        }
                    }
                }, {
                    text: 'No',
                    hidden: hideCancel ? true : false,
                    handler: function () {
                        errorWindow.close();
                        if (field != null && field != undefined) {
                            field.setValue(oldValue);
                        }
                    }
                }],
                listeners: {
                    // focus ok button on show
                    show: function () {
                        var okButton = this.down('button[text="' + (buttonText ? buttonText : 'OK') + '"]');
                        if (okButton) {
                            okButton.focus();
                        }
                    },
                    close: function () {
                        me.errorWindow = null;
                    }
                }
            });
            me.errorWindow = errorWindow;
            errorWindow.show();
        }
    },
    showProgressWin : function(msg, progressText) {
        // Progress msg
        Ext.MessageBox.show({
            msg : (msg != "") ? msg : 'Saving, please wait...',
            progressText : progressText,
            width : 300,
            alwaysOnTop: true,
            wait : true,
            waitConfig : {
                interval : 200
            }
        });
    },
    onBatchDefaultsCheckBoxSelect: function (field, newValue, oldValue, eOpts) {
        var me = this;
        var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
        me.lookupReference('removeRow').enable();
        if (selectedRecord.length == 1) {
            var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
            me.lookupReference('Duplicate').setDisabled(!isCombined);
            me.lookupReference('CopyDown').setDisabled(isCombined);
            me.lookupReference('delete').enable();
        }else if(selectedRecord.length ==0){
            me.lookupReference('removeRow').disable();
            me.lookupReference('CopyDown').disable();
            me.lookupReference('Duplicate').disable();
            me.lookupReference('delete').disable();
        }else{
            me.lookupReference('removeRow').enable();
            me.lookupReference('CopyDown').disable();
            me.lookupReference('Duplicate').disable();
            me.lookupReference('delete').enable();
        }
    },

    showProgressWindow : function(msg, progressText) {
        Ext.MessageBox.show({
            msg : (msg != "") ? msg : 'Loading, please wait...',
            progressText : progressText,
            alwaysOnTop: true,
            width : 300,
            wait : true,
            waitConfig : {
                interval : 200
            }
        });
    },
    onStartDateBlur: function (field, e, eOpts) {
        var me = this;
        if(field.getValue() != null ){
            var grid = field.up('grid');
            var rowId = grid.getNavigationModel().actionPosition != null ? grid.getNavigationModel().actionPosition.rowIdx : grid.getNavigationModel().recordIndex;
            var record = grid.getStore().getData().getAt(rowId);
            if (record && record.get('workEndDate') == "") {
                if (record.get('workStartDate') != null) {
                    record.set('workEndDate', field.getValue());
                }
            }
            me.lookupReference('batchdefaultsave').enable();
        }
    },
    onClearPayType: function (field, e, eOpts) {
        var me = this;
        var fieldRef = field.reference.substring(1);
        me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue(null);
        me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue(null);
        me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue(null);
        me.lookupReference('amt'.concat(fieldRef)).setValue(null);
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        for(var i=0;i<gridData.length;i++){
            gridData.getAt(i).set('payUnits'.concat(fieldRef), null);
        }
    },
    onDeletePayType: function (field, e, eOpts) {
        var me = this;
        var fieldRef = field.reference.substring(1);
        me.lookupReference('payTypeTxtField'.concat(fieldRef)).setValue(null);
        me.lookupReference('payTypeDescription'.concat(fieldRef)).setValue(null);
        me.lookupReference('payTypeIdTxtField'.concat(fieldRef)).setValue(null);
        me.lookupReference('amt'.concat(fieldRef)).setValue(null);
        var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
        for(var i=0;i<gridData.length;i++){
            gridData.getAt(i).set('payUnits'.concat(fieldRef), null);
        }
        me.lookupReference('payUnits'.concat(fieldRef)).hide();
        if (fieldRef > 5) {
            me.addCount == 5 ? me.lookupReference('addPayType').enable() : me.addCount == 1 ? me.lookupReference('removePayType').disable() : null;
            me.addCount--;
        }
    },
    onSpecialKey: function (field, e) {
        if (e.getKey() == e.ENTER) {
            // make this work same as tab
            var grid = field.up('grid');
            var store = grid.getStore();
            var record = grid.getSelection()[0];
            var index = store.indexOf(record);
            if (index == store.getCount() - 1) {
                grid.getPlugin('cellediting').startEditByPosition({
                    row: index,
                    column: 1
                });
            } else {
                grid.getPlugin('cellediting').startEditByPosition({
                    row: index + 1,
                    column: 0
                });
            }
        }
    },

    onAfterRender: function () {
        var me = this;
        var batchDefaultStore = me.lookupReference('batchDefualtsFGrid').getStore();
        for (var i = 0; i < 5; i++) {
            batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
        }
        me.lookupReference('removeRow').disable();
        //me.lookupReference('batchdefaultsave').disable();
    },
    onEndDateSpecialKey: function (field, e,newValue,oldValue) {
        var me = this;
        if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
            me.onEndDateChange(field, newValue, oldValue);
        }
    },

    sendAjaxRequestForCheckForExistingTimecards: function (serviceUrl, batchGrossDefaultsDtoList) {
        Ext.Ajax.setTimeout(360000);
        Ext.Ajax.request({
            url: serviceUrl,
            timeout: 360000, // 120 seconds
            method: 'POST',
            jsonData: batchGrossDefaultsDtoList,
            success: function (response) {
                try {
                } catch (ex) {
                    Ext.MessageBox.hide();
                    if (ex.Message) {
                        Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
                    }
                }
            },
            failure: function (response) {
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });
    },

    validateDates : function (dateList) {
        var me = this;
        if (!Ext.isEmpty(Helper.getCurrentClientData().hasPayPeriod) && Helper.getCurrentClientData().hasPayPeriod === 1
            && !Ext.isEmpty(Helper.getCurrentClientData().payPeriodSOW) && Helper.getCurrentClientData().payPeriodSOW.toLowerCase() === 'Semi-monthly'.toLowerCase()) {
            if (dateList.length > 0) {
                var firstPeriod = me.getPayPeriod(dateList[0].workStartDate);
                var firstMonth = new Date(dateList[0].workStartDate).getMonth();
                var firstYear = new Date(dateList[0].workStartDate).getFullYear();

                for (var i = 0; i < dateList.length; i++) {
                    var dto = dateList[i];
                    var startDate = new Date(dto.workStartDate);
                    var endDate = new Date(dto.workEndDate);

                    var startPeriod = me.getPayPeriod(startDate);
                    var endPeriod = me.getPayPeriod(endDate);

                    if (
                        startDate.getMonth() !== endDate.getMonth() ||
                        startDate.getFullYear() !== endDate.getFullYear() ||
                        startPeriod !== firstPeriod ||
                        endPeriod !== firstPeriod ||
                        startDate.getMonth() !== firstMonth ||
                        startDate.getFullYear() !== firstYear
                    ) {
                        return {
                            isValid: false,
                            message: "Work dates must be within the same semi-monthly pay period (1–15 or 16–EOM)."
                        };
                    }
                }
            }
        }
        return { isValid: true };
    },

    getPayPeriod : function(date) {
        var date = new Date(date);
        var day = date.getDate();
        return day <= 15 ? '1-15' : '16-EOM';
    }

});