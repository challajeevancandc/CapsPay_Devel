Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.rules-vacationaccrual-viewctrl',
    /*
     * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
     */
    mixins: ['CapsPay.util.CommonToolbarFunction'],

    isExcludeFromCalculation: false,
    isFrontLoaded: false,
    initViewModel: function (viewModel) {
        const me = this;
        const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
        me.lookupReference('baseHourPerYear').setValue(2080);
        me.fetchVacationAccrual(clientCmb.getValue());
        me.lookupReference('btnAddToEmployee').setDisabled(true);
        me.lookupReference('btnClear').setDisabled(true);
        me.lookupReference('Band1Form').items.items[6].setDisabled(true);
        me.lookupReference('Band2Form').items.items[6].setDisabled(true);
        me.lookupReference('Band3Form').items.items[6].setDisabled(true);
        me.lookupReference('Band4Form').items.items[6].setDisabled(true);
        me.lookupReference('Band5Form').items.items[6].setDisabled(true);
        var emoplyeeDetailsStore = me.getStore('vacationAccrualFormStore');
        emoplyeeDetailsStore.getProxy().setExtraParams({
            clientId: clientCmb.getValue()
        });
        emoplyeeDetailsStore.load(function (records, operation, success) {
            if (success) {
                me.lookupReference('vacationAccrualGrid').getStore().loadData(records);
                var grid = me.lookupReference('vacationAccrualGrid');
                for(var i=0;i<records.length;i++){
                    if(records[i].data.isExcludeFromCalculation == 1){
                        grid.getView().getRow(i).style.color = 'red';
                    }
                }
            }
        });
    },
    onSaveBtnClick: function () {
        const me = this;
        const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
        me.setformData(accrualModel);
        accrualModel.isDeleted = 0;
        if ((accrualModel.band1AccrualHours != 0 && accrualModel.band1MaxAccrualHours) && accrualModel.band1AccrualHours > accrualModel.band1MaxAccrualHours) {
            Helper.showMessage('Error', 'Accrual Hours can not greater than max accrual hours', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if ((accrualModel.band2AccrualHours != 0 && accrualModel.band2MaxAccrualHours) && accrualModel.band2AccrualHours > accrualModel.band2MaxAccrualHours) {
            Helper.showMessage('Error', 'Accrual Hours can not greater than max accrual hours', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if ((accrualModel.band3AccrualHours && accrualModel.band3MaxAccrualHours) && accrualModel.band3AccrualHours > accrualModel.band3MaxAccrualHours) {
            Helper.showMessage('Error', 'Accrual Hours can not greater than max accrual hours', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if ((accrualModel.band4AccrualHours && accrualModel.band4MaxAccrualHours) && accrualModel.band4AccrualHours > accrualModel.band4MaxAccrualHours) {
            Helper.showMessage('Error', 'Accrual Hours can not greater than max accrual hours', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if ((accrualModel.band5AccrualHours && accrualModel.band5MaxAccrualHours) && accrualModel.band5AccrualHours > accrualModel.band5MaxAccrualHours) {
            Helper.showMessage('Error', 'Accrual Hours can not greater than max accrual hours', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        me.submitFormDetails(accrualModel);
        Helper.showProgressWin('Updating, please wait...', '');
    },

    submitFormDetails: function (formValues) {
        var me = this;
        Ext.Ajax.request({
            url: 'vacationAccrualController/saveVacationAccrual',
            timeout: 360000,
            method: 'POST',
            async: false,
            jsonData: formValues,
            success: function (response) {
                try {
                    var result = Ext.decode(response.responseText);
                    me.fetchVacationAccrual(result.clientId);
                } catch (ex) {
                    // Hide the progress bar upon success of operation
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
    fetchVacationAccrual: function (clientId) {
        var me = this;
        Helper.showProgressWin('Loading, please wait...', 'Loading..');
        var paramsObject = {
            clientId: clientId
        };
        Ext.Ajax.request({
            url: 'vacationAccrualController/fetchVacationAccrual',
            timeout: 320000,
            method: 'GET',
            params: paramsObject,
            success: function (response) {
                try {
                    if (response.responseText) {
                        const record = Ext.decode(response.responseText);
                        if (record != undefined) {
                            const accrualModel1 = Ext.create('CapsPay.model.rules.VacationAccrual');
                            me.lookupReference('isActive').setValue(record.isActive);
                            me.lookupReference('waitPeriod').setValue(record.waitPeriod);
                            me.lookupReference('updateUser').setValue(record.updateUser);
                            me.lookupReference('updateDatetime').setValue(Ext.util.Format.date(new Date(record.updateDatetime), Helper.getDefaultDateTimeFormat()));
                            me.lookupReference('isOverride').setValue(record.isOverride == 1 ? true : false);
                            Ext.apply(accrualModel1.data, record);
                            me.lookupReference('Band1Form').loadRecord(accrualModel1);
                            me.lookupReference('Band2Form').loadRecord(accrualModel1);
                            me.lookupReference('Band3Form').loadRecord(accrualModel1);
                            me.lookupReference('Band4Form').loadRecord(accrualModel1);
                            me.lookupReference('Band5Form').loadRecord(accrualModel1);
                            var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
                            if (deleteBtn) {
                                deleteBtn.setDisabled(false);
                            }
                            if (record != undefined) {
                                Ext.MessageBox.hide();
                            }
                        }
                    } else {
                        me.lookupReference('waitPeriod').setValue(0);
                        const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
                        me.lookupReference('Band1Form').loadRecord(accrualModel);
                        me.lookupReference('Band2Form').loadRecord(accrualModel);
                        me.lookupReference('Band3Form').loadRecord(accrualModel);
                        me.lookupReference('Band4Form').loadRecord(accrualModel);
                        me.lookupReference('Band5Form').loadRecord(accrualModel);
                        me.lookupReference('updateUser').setValue('');
                        me.lookupReference('updateDatetime').setValue('');
                        Ext.MessageBox.hide();
                    }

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
    onDeleteBtnClick: function (btn) {
        const me = this;
        const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
        me.setformData(accrualModel);
        accrualModel.isDeleted = 1;
        me.lookupReference('isActive').setValue(false);
        me.submitFormDetails(accrualModel);
        Helper.showProgressWin('Updating, please wait...', '');
    },
    setformData: function (accrualModel) {
        const me = this;
        const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
        const waitPeriod = me.lookupReference('waitPeriod').getValue();
        const isActive = me.lookupReference('isActive').getValue();
        const band1 = me.lookupReference('Band1Form').getValues();
        const band2 = me.lookupReference('Band2Form').getValues();
        const band3 = me.lookupReference('Band3Form').getValues();
        const band4 = me.lookupReference('Band4Form').getValues();
        const band5 = me.lookupReference('Band5Form').getValues();
        const isOverride = me.lookupReference('isOverride').getValue();
        if (accrualModel != undefined) {
            accrualModel.clientId = clientCmb.getValue();
            accrualModel.waitPeriod = waitPeriod == null || waitPeriod == '' || waitPeriod == undefined ? 0 : parseInt(waitPeriod);
            accrualModel.band1Duration = isNaN(band1.band1Duration) || band1.band1Duration == '' ? 0 : parseInt(band1.band1Duration);
            accrualModel.band1AccrualHours = isNaN(band1.band1AccrualHours) || band1.band1AccrualHours == '' ? 0 : parseInt(band1.band1AccrualHours);
            accrualModel.band1MaxAccrualHours = isNaN(band1.band1MaxAccrualHours) || band1.band1MaxAccrualHours == '' ? 0 : parseInt(band1.band1MaxAccrualHours);
            accrualModel.band2Duration = isNaN(band2.band2Duration) || band2.band2Duration == '' ? 0 : parseInt(band2.band2Duration);
            accrualModel.band2AccrualHours = isNaN(band2.band2AccrualHours) || band2.band2AccrualHours == '' ? 0 : parseInt(band2.band2AccrualHours);
            accrualModel.band2MaxAccrualHours = isNaN(band2.band2MaxAccrualHours) || band2.band2MaxAccrualHours == '' ? 0 : parseInt(band2.band2MaxAccrualHours);
            accrualModel.band3Duration = isNaN(band3.band3Duration) || band3.band3Duration == '' ? 0 : parseInt(band3.band3Duration);
            accrualModel.band3AccrualHours = isNaN(band3.band3AccrualHours) || band3.band3AccrualHours == '' ? 0 : parseInt(band3.band3AccrualHours);
            accrualModel.band3MaxAccrualHours = isNaN(band3.band3MaxAccrualHours) || band3.band3MaxAccrualHours == '' ? 0 : parseInt(band3.band3MaxAccrualHours);
            accrualModel.band4Duration = isNaN(band4.band4Duration) || band4.band4Duration == '' ? 0 : parseInt(band4.band4Duration);
            accrualModel.band4AccrualHours = isNaN(band4.band4AccrualHours) || band4.band4AccrualHours == '' ? 0 : parseInt(band4.band4AccrualHours);
            accrualModel.band4MaxAccrualHours = isNaN(band4.band4MaxAccrualHours) || band4.band4MaxAccrualHours == '' ? 0 : parseInt(band4.band4MaxAccrualHours);
            accrualModel.band5Duration = isNaN(band5.band5Duration) || band5.band5Duration == '' ? 0 : parseInt(band5.band5Duration);
            accrualModel.band5AccrualHours = isNaN(band5.band5AccrualHours) || band5.band5AccrualHours == '' ? 0 : parseInt(band5.band5AccrualHours);
            accrualModel.band5MaxAccrualHours = isNaN(band5.band5MaxAccrualHours) || band5.band5MaxAccrualHours == '' ? 0 : parseInt(band5.band5MaxAccrualHours);
            accrualModel.vacationAccrualId = parseInt(band1.vacationAccrualId);
            accrualModel.band1AccrualRate = band1.band1AccrualHours / 2080;
            accrualModel.band2AccrualRate = band2.band2AccrualHours / 2080;
            accrualModel.band3AccrualRate = band3.band3AccrualHours / 2080;
            accrualModel.band4AccrualRate = band4.band4AccrualHours / 2080;
            accrualModel.band5AccrualRate = band5.band5AccrualHours / 2080;
            accrualModel.isActive = isActive ? 1 : 0;
            accrualModel.band1OverrideAccrualRate=(isNaN(band1.band1OverrideAccrualRate) || band1.band1OverrideAccrualRate == '') ? 0.00 : parseFloat(band1.band1OverrideAccrualRate);
            accrualModel.band2OverrideAccrualRate=(isNaN(band2.band2OverrideAccrualRate) || band2.band2OverrideAccrualRate == '') ? 0.00 : parseFloat(band2.band2OverrideAccrualRate);
            accrualModel.band3OverrideAccrualRate=(isNaN(band3.band3OverrideAccrualRate) || band3.band3OverrideAccrualRate == '') ? 0.00 : parseFloat(band3.band3OverrideAccrualRate);
            accrualModel.band4OverrideAccrualRate=(isNaN(band4.band4OverrideAccrualRate) || band4.band4OverrideAccrualRate == '') ? 0.00 : parseFloat(band4.band4OverrideAccrualRate);
            accrualModel.band5OverrideAccrualRate=(isNaN(band5.band5OverrideAccrualRate) || band5.band5OverrideAccrualRate == '') ? 0.00 : parseFloat(band5.band5OverrideAccrualRate);
            accrualModel.isOverride = isOverride ? 1 : 0;
            if (band1.vacationAccrualId) {
                accrualModel.updatedBy = Helper.getLoginUserId();
            }
        }
    },
    onRefreshBtnClick: function () {
        const me = this;
        const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
        me.fetchVacationAccrual(clientCmb.getValue());
        var emoplyeeDetailsStore = me.getStore('vacationAccrualFormStore');
        emoplyeeDetailsStore.getProxy().setExtraParams({
            clientId: clientCmb.getValue()
        });
        emoplyeeDetailsStore.load(function (records, operation, success) {
            if (success) {
                me.lookupReference('vacationAccrualGrid').getStore().loadData(records);
            }
        });
    },
    onClearBtnClick: function () {
        const me = this;
        me.lookupReference('waitPeriod').setValue(0);
        const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
        me.lookupReference('Band1Form').loadRecord(accrualModel);
        me.lookupReference('Band2Form').loadRecord(accrualModel);
        me.lookupReference('Band3Form').loadRecord(accrualModel);
        me.lookupReference('Band4Form').loadRecord(accrualModel);
        me.lookupReference('Band5Form').loadRecord(accrualModel);
    },
    onBand1AccrualHoursChange: function (combo, newValue, oldValue) {
        const me = this;
        const maxAccHours = me.lookupReference('Band1Form').getValues().band1MaxAccrualHours;
        newValue = me.lookupReference('Band1Form').getValues().band1AccrualHours / 2080;
        me.lookupReference('Band1Form').items.items[5].setValue(newValue.toFixed(6));
    },
    onBand2AccrualHoursChange: function (combo, newValue, oldValue) {
        const me = this;
        const maxAccHours = me.lookupReference('Band2Form').getValues().band2MaxAccrualHours;
        newValue = newValue / 2080;
        me.lookupReference('Band2Form').items.items[5].setValue(newValue.toFixed(6));
    },
    onBand3AccrualHoursChange: function (combo, newValue, oldValue) {
        const me = this;
        const maxAccHours = me.lookupReference('Band3Form').getValues().band3MaxAccrualHours;
        newValue = newValue / 2080;
        me.lookupReference('Band3Form').items.items[5].setValue(newValue.toFixed(6));
    },
    onBand4AccrualHoursChange: function (combo, newValue, oldValue) {
        const me = this;
        const maxAccHours = me.lookupReference('Band4Form').getValues().band4MaxAccrualHours;
        newValue = newValue / 2080;
        me.lookupReference('Band4Form').items.items[5].setValue(newValue.toFixed(6));
    },
    onBand5AccrualHoursChange: function (combo, newValue, oldValue) {
        const me = this;
        const maxAccHours = me.lookupReference('Band5Form').getValues().band5MaxAccrualHours;
        newValue = newValue / 2080;
        me.lookupReference('Band5Form').items.items[5].setValue(newValue.toFixed(6));
    },
    onEnterKeyPressed: function (field, e) {
        var me = this;
        if (e.getKey() == e.ENTER) {
            me.onFindEorEmployeeBtnClick();
        }
    },
    onFindEorEmployeeBtnClick: function () {
        var me = this;
        var eorId = Helper.getEorId();
        var ssnField = me.lookupReference('txtSSN');
        var ssn = ssnField.getValue();
        ssn = ssn.replace(/-/g, "");
        var regExp = /^\d{9}$/;
        if (!regExp.test(ssn)) {
            Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
            ssnField.focus();
            return;
        }
        var params = {
            'eorId': eorId,
            'searchBy': ssn,
            'searchType': 'SSN'
        };
        me.getEorEmployeeList(params);
    },
    getEorEmployeeList: function (params) {
        try {
            var me = this;
            var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
            var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
            eorEmployeeSearchViewController.parentViewController = me;
            Helper.showProgressWin('Loading...', 'Please wait...');
            eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
            if (params.searchType == "SSN") {
                eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
            }
            var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
            eorEmployeeSearchStore.getProxy().setExtraParams(params);
            eorEmployeeSearchStore.load(function (records, operation, success) {
                if (success) {
                    var txtSSN = me.lookupReference('txtSSN');
                    Ext.MessageBox.hide();
                    var selectedRecord = eorEmployeeSearchStore.getAt(0);
                    var ssn = txtSSN.getValue();
                    ssn = ssn.replace(/-/g, "");
                    if (eorEmployeeSearchStore.getCount() == 0) {
                        eorEmployeeSearchWindow.destroy();
                        Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
                        me.lookupReference('txtLastName').setValue('');
                        me.lookupReference('txtFirstName').setValue('');
                        me.lookupReference('txtEmployeeType').setValue('');
                        me.lookupReference('eorEmployeeId').setValue('');
                        me.lookupReference('txtHireDate').setValue('');
                    } else if (eorEmployeeSearchStore.getCount() == 1) {
                        if (selectedRecord.get('ssn') != ssn) {
                            eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
                            eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
                        } else {
                            me.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
                            me.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
                            me.lookupReference('txtEmployeeType').setValue(selectedRecord.get('employeeType'));
                            me.lookupReference('eorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
                            me.fetchEmployeeDetails(selectedRecord.get('eorEmployeeId'));
                            // close the window
                            eorEmployeeSearchWindow.destroy();
                            txtSSN.focus(false, 10);
                        }
                    } else {
                        if (selectedRecord.get('ssn') != ssn) {
                            eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
                            eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
                        }
                    }
                }
            });
        } catch (e) {
            Ext.log.error(this.$className + ': Unhandled Exception: ', e.description || e.message);
            throw e;
        }
    },
    convert: function (dateofjoining) {
        return Ext.util.Format.date(new Date(dateofjoining));
    },
    onAddToEmployeeBtnClick: function () {
        const me = this;
        const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
        const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrualEmployee');
        accrualModel.eorEmployeeId = parseInt(me.lookupReference('eorEmployeeId').getValue());
        accrualModel.clientId = clientCmb.getValue();
        accrualModel.hireDate = me.lookupReference('txtHireDate').getValue();
        accrualModel.isDeleted = 0;
        accrualModel.updatedBy = Helper.getLoginUserId();
        if (accrualModel.hireDate == null || accrualModel.hireDate === '' || accrualModel.hireDate === undefined) {
            Helper.showMessage('Error', 'Please enter Hire Date', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if (accrualModel.hireDate > new Date()) {
            Helper.showMessage('Error', 'Hire Date can not be future date', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        if(!me.lookupReference('vacationEmpSearchForm').isValid()){
            //Helper.showMessage('Warning', 'Invalid Hire Date. It must be in the format of Y-m-d.', Ext.MessageBox.OK, Ext.MessageBox.INFO);
            return;
        }
        var isPerPayPeriod = me.lookupReference('isPerPayPeriod') ? me.lookupReference('isPerPayPeriod').getValue() : null;
        var flatUnits = me.lookupReference('flatUnits') ? parseFloat(me.lookupReference('flatUnits').getValue() || 0) : 0;
        if (isPerPayPeriod != null && isPerPayPeriod && flatUnits <= 0) {
            Helper.showMessage('Error', 'Flat Units must be greater than 0 when Per Pay Period is checked.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
            return;
        }
        accrualModel.isPerPayPeriod = isPerPayPeriod ? 1 : 0;
        accrualModel.flatUnits = flatUnits > 0 ? flatUnits : null;
        accrualModel.isExcludeFromCalculation = me.lookupReference('isExcludeFromCalculation').getValue() ? 1 : 0;
        accrualModel.vacationAccrualEmployeeId = me.lookupReference('vacationAccrualEmployeeId').getValue() != '' ? parseInt(me.lookupReference('vacationAccrualEmployeeId').getValue()) : null;
        accrualModel.isFrontLoaded = me.lookupReference('isFrontLoaded').getValue() ? 1 : 0;
        accrualModel.frontLoadHours = me.lookupReference('isFrontLoaded').getValue() ? me.lookupReference('frontLoadHours').getValue() : 0;
        me.submitEmployeeDetails(accrualModel);
        Helper.showProgressWin('Updating, please wait...', '');
        var emoplyeeDetailsStore = me.getStore('vacationAccrualFormStore');
        emoplyeeDetailsStore.getProxy().setExtraParams({
            clientId: clientCmb.getValue()
        });
        emoplyeeDetailsStore.load(function (records, operation, success) {
            if (success) {
                me.lookupReference('vacationAccrualGrid').getStore().loadData(records);
                // change the color of the row based on the value of isExcludeFromCalculationn to red
                var grid = me.lookupReference('vacationAccrualGrid');
                for(var i=0;i<records.length;i++){
                    if(records[i].data.isExcludeFromCalculation == 1){
                        // grid.getView().getRow(i).style.backgroundColor = `red`;//grid.getView().getRow(1).style.backgroundColor = 'grey'
                        grid.getView().getRow(i).style.color = 'red';
                    }
                }
            }
        });
    },
    submitEmployeeDetails: function (formValues) {
        var me = this;
        Ext.Ajax.request({
            url: 'vacationAccrualController/saveVacationAccrualEmployee',
            timeout: 360000,
            method: 'POST',
            async: false,
            jsonData: formValues,
            success: function (response) {
                try {
                    if (response.responseText) {
                        const record = Ext.decode(response.responseText);
                        if (record != undefined) {
                            me.fetchEmployeeDetails(record.eorEmployeeId);
                        }
                    }
                } catch (ex) {
                    // Hide the progress bar upon success of operation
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
                throw new Error(response.responseText);
            }
        });
    },
    fetchEmployeeDetails: function (eorEmployeeId) {
        var me = this;
        var paramsObject = {
            'clientId': Helper.getClientId(),
            'eorEmployeeId': eorEmployeeId
        }
        Ext.Ajax.request({
            url: 'vacationAccrualController/getDateOfJoining',
            timeout: 320000,
            method: 'GET',
            params: paramsObject,
            success: function (response) {
                try {
                    if (response.responseText) {
                        const record = Ext.decode(response.responseText);
                        if (record != undefined) {
                            me.lookupReference('txtHireDate').setValue(record.hireDate);
                            me.lookupReference('txtHireDate').setReadOnly(true);
                            me.lookupReference('btnAddToEmployee').setDisabled(true);
                            me.lookupReference('btnClear').setDisabled(false);
                            me.lookupReference('isExcludeFromCalculation').setRawValue(record.isExcludeFromCalculation == 1 ? true : false);
                            if(record.hireDate == null && record.hireDate == undefined && record.hireDate == ''){
                                me.lookupReference('isExcludeFromCalculation').disable();
                                me.lookupReference('isFrontLoaded').disable();
                            }else{
                                me.isExcludeFromCalculation = record.isExcludeFromCalculation == 1 ? true : false;
                                me.isFrontLoaded = record.isFrontLoaded == 1 ? true : false;
                                me.lookupReference('isExcludeFromCalculation').enable();
                                me.lookupReference('isFrontLoaded').enable();
                            }
                            me.lookupReference('isFrontLoaded').setValue(record.isFrontLoaded == 1 ? true : false);
                            me.lookupReference('vacationAccrualEmployeeId').setValue(record.vacationAccrualEmployeeId);
                            me.lookupReference('frontLoadHours').setRawValue(record.frontLoadHours);
                            record.isFrontLoaded == 1 ? me.lookupReference('frontLoadHours').enable() : me.lookupReference('frontLoadHours').disable();
                            me.lookupReference('employeeUpdateUser').setValue(record.updateUser);
                            me.lookupReference('employeeUpdateDatetime').setValue(Ext.util.Format.date(new Date(record.updateDatetime), Helper.getDefaultDateTimeFormat()));
                            me.lookupReference('isPerPayPeriod').setValue(record.isPerPayPeriod);
                            me.lookupReference('flatUnits').setValue(record.flatUnits);
                            Ext.MessageBox.hide();
                        }
                    } else {
                        me.lookupReference('btnAddToEmployee').setDisabled(false);
                        me.lookupReference('btnClear').setDisabled(false);
                        me.lookupReference('txtHireDate').setValue('');
                        me.lookupReference('txtHireDate').setReadOnly(false);
                        me.lookupReference('isExcludeFromCalculation').setValue(false);
                        me.lookupReference('isExcludeFromCalculation').disable();
                        me.lookupReference('vacationAccrualEmployeeId').setValue('');
                        me.lookupReference('isFrontLoaded').setValue(false);
                        me.lookupReference('frontLoadHours').setRawValue('');
                        me.lookupReference('frontLoadHours').disable();
                        me.lookupReference('isPerPayPeriod').reset();
                        me.lookupReference('flatUnits').reset();
                        Ext.MessageBox.hide();
                    }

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
    onEmployeeClearBtnClick: function () {
        const me = this;
        me.lookupReference('eorEmployeeId').setValue('');
        me.lookupReference('txtHireDate').setValue('');
        me.lookupReference('txtSSN').setValue('');
        me.lookupReference('txtLastName').setValue('');
        me.lookupReference('txtFirstName').setValue('');
        me.lookupReference('txtEmployeeType').setValue('');
        me.lookupReference('isExcludeFromCalculation').setValue(false);
        me.lookupReference('isExcludeFromCalculation').disable();
        me.lookupReference('vacationAccrualEmployeeId').setValue('');
        me.lookupReference('isFrontLoaded').setValue(false);
        me.lookupReference('frontLoadHours').setRawValue('');
        me.lookupReference('frontLoadHours').disable();
        me.lookupReference('isPerPayPeriod').reset();
        me.lookupReference('flatUnits').reset();
    },
    onExcludeFromCalculation: function (checkbox, newValue, oldValue) {
        var me = this;
        if(me.lookupReference('txtHireDate').readOnly ){
            me.isExcludeFromCalculation != newValue ? me.lookupReference('btnAddToEmployee').enable() : me.lookupReference('btnAddToEmployee').disable();
        }
    },
    onIsFrontLoadChange: function (checkbox, newValue, oldValue) {
        var me = this;
        if(me.lookupReference('txtHireDate').readOnly){
            me.isFrontLoaded != newValue ? me.lookupReference('btnAddToEmployee').enable() : me.lookupReference('btnAddToEmployee').disable();
            newValue ? me.lookupReference('frontLoadHours').enable() : me.lookupReference('frontLoadHours').disable();

        }

    },
    onFrontLoadHoursChange: function (field, newValue, oldValue) {
        var me = this;
        me.lookupReference('btnAddToEmployee').enable();
    },

    onOverrideChange: function (checkbox, newValue, oldValue) {
        var me = this;
        if (newValue) {
            me.lookupReference('Band1Form').items.items[3].setDisabled(true);
            me.lookupReference('Band2Form').items.items[3].setDisabled(true);
            me.lookupReference('Band3Form').items.items[3].setDisabled(true);
            me.lookupReference('Band4Form').items.items[3].setDisabled(true);
            me.lookupReference('Band5Form').items.items[3].setDisabled(true);
            me.lookupReference('Band1Form').items.items[3].setValue(0.00);
            me.lookupReference('Band2Form').items.items[3].setValue(0.00);
            me.lookupReference('Band3Form').items.items[3].setValue(0.00);
            me.lookupReference('Band4Form').items.items[3].setValue(0.00);
            me.lookupReference('Band5Form').items.items[3].setValue(0.00);
            me.lookupReference('Band1Form').items.items[5].setValue(0.00);
            me.lookupReference('Band2Form').items.items[5].setValue(0.00);
            me.lookupReference('Band3Form').items.items[5].setValue(0.00);
            me.lookupReference('Band4Form').items.items[5].setValue(0.00);
            me.lookupReference('Band5Form').items.items[5].setValue(0.00);
            me.lookupReference('Band1Form').items.items[6].setDisabled(false);
            me.lookupReference('Band2Form').items.items[6].setDisabled(false);
            me.lookupReference('Band3Form').items.items[6].setDisabled(false);
            me.lookupReference('Band4Form').items.items[6].setDisabled(false);
            me.lookupReference('Band5Form').items.items[6].setDisabled(false);

        } else {
            me.lookupReference('Band1Form').items.items[3].setDisabled(false);
            me.lookupReference('Band2Form').items.items[3].setDisabled(false);
            me.lookupReference('Band3Form').items.items[3].setDisabled(false);
            me.lookupReference('Band4Form').items.items[3].setDisabled(false);
            me.lookupReference('Band5Form').items.items[3].setDisabled(false);
            me.lookupReference('Band1Form').items.items[6].setDisabled(true);
            me.lookupReference('Band2Form').items.items[6].setDisabled(true);
            me.lookupReference('Band3Form').items.items[6].setDisabled(true);
            me.lookupReference('Band4Form').items.items[6].setDisabled(true);
            me.lookupReference('Band5Form').items.items[6].setDisabled(true);
            me.lookupReference('Band1Form').items.items[6].setValue(0.00);
            me.lookupReference('Band2Form').items.items[6].setValue(0.00);
            me.lookupReference('Band3Form').items.items[6].setValue(0.00);
            me.lookupReference('Band4Form').items.items[6].setValue(0.00);
            me.lookupReference('Band5Form').items.items[6].setValue(0.00);
        }
    },
    onPerPayPeriodChange: function(checkbox, newValue, oldValue, eOpts) {
        var me = this;
        var isPerPayPeriod = me.lookupReference('isPerPayPeriod');
        var flatUnits = me.lookupReference('flatUnits');
        if (flatUnits && isPerPayPeriod && isPerPayPeriod.getValue()) {
            flatUnits.enable();
        } else if (flatUnits && isPerPayPeriod && !isPerPayPeriod.getValue()) {
            flatUnits.reset();
            flatUnits.disable();
        }
    }
});