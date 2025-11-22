/**
 * view controller of setup's min call set up detail view
 *
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpController', {
    extend: 'Ext.app.ViewController',
    /*
     * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
     */
    mixins: ['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.setup-mincallsetup-viewctrl',

    getMinimumCallSetupListByContractId: function () {
        var contractCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
        var minimumCallSetupListStore = this.getStore('minCallSetUpList');
        // load minimum call setup list
        Helper.getStoreRecordsBasedUponId(minimumCallSetupListStore, contractCmb);
    },

    onContractSelect: function (cmb, rec, eOpts) {
        var me = this;
        me.resetFormFields(me.lookupReference('minCallSetUpForm'));
        me.clearComboStore();
        var contractNameCmb = me.lookupReference('mincalsetupContractNameCmb');
        var unionLocalStore = me.getStore('contractUnionComboListByContractId');
        var store = me.getStore('minCallSetUpList');

        if (contractNameCmb.getValue()) {
            // To populate Union Local Combo based on contractID
            unionLocalStore.getProxy().setExtraParams({
                'contractId': contractNameCmb.getValue()
            });
            unionLocalStore.load(function (records, operation, success) {
                if (success) {
                    if (unionLocalStore.getCount() == 1) {
                        var selectedRecord = unionLocalStore.getAt(0);
                        var unoinCombo = me.lookupReference('contractUnoinLocalCmb');
                        unoinCombo.select(selectedRecord);
                        unoinCombo.fireEvent('select', unoinCombo, selectedRecord);

                    }
                }
            });
            // To get min call setup list based on contractID
            store.getProxy().setExtraParams({
                'contractId': contractNameCmb.getValue()
            });
            store.load();

            me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
            // Searching the save button
            var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
            if (saveBtn) {
                // enabling save button
                saveBtn.setDisabled(false);
            }
        }
    },
    loadMincallSetupList: function (isGridListReload) {
        var me = this;
        me.clearComboStore(true, true, true, true);
        var contractNameCmb = me.lookupReference('mincalsetupContractNameCmb');
        if (contractNameCmb.getSelectedRecord())
            // this.lookupReference('txtContractType').setValue(contractNameCmb.getSelectedRecord().get('contractType'));
            var unionLocalStore = me.getStore('contractUnionComboListByContractId');
        var store = me.getStore('minCallSetUpList');

        if (contractNameCmb.getValue()) {
            // To populate Union Local Combo based on contractID
            unionLocalStore.getProxy().setExtraParams({
                'contractId': contractNameCmb.getValue()
            });

            unionLocalStore.load(function (records, operation, success) {
                if (success) {
                    if (unionLocalStore.getCount() == 1) {
                        var selectedRecord = unionLocalStore.getAt(0);
                        var unionCombo = me.lookupReference('contractUnoinLocalCmb');
                        unionCombo.select(selectedRecord);
                        unionCombo.fireEvent('select', unionCombo, selectedRecord);
                    }
                }
            });

            if (isGridListReload) {
                store.removeAll();
                store.getProxy().setExtraParams({
                    'contractId': contractNameCmb.getValue()
                });
                store.load();
            }

            me.populateWorkZone(contractNameCmb.getSelectedRecord().get('contractType'));
            // Searching the save button
            var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
            var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
            if (saveBtn) {
                // enabling save button
                saveBtn.setDisabled(false);
            }
            if (refreshBtn) {
                // enabling refresh button
                refreshBtn.setDisabled(false);
            }
        }

    },

    // Reseting the form
    onClearBtnClick: function (btn) {
        var me = this;
        me.loadMincallSetupList(false);
        me.resetFormFields(me.lookupReference('minCallSetUpForm'));
    },

    clearComboStore: function (isUnion, isSchedule, isOccCode, isWorkZone) {
        var me = this;
        if (isUnion) {
            var unionLocalStore = me.getStore('contractUnionComboListByContractId');
            unionLocalStore.removeAll();
            me.lookupReference('contractUnoinLocalCmb').clearValue();
        }
        if (isSchedule) {
            var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
            contractUnionScheduleStore.removeAll();
            me.lookupReference('contractUnoinScheduleCmb').clearValue();
        }
        if (isOccCode) {
            var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
            contractUnionScheduleOccStore.removeAll();
            me.lookupReference('occupationCodeCmb').clearValue();
        }
        if (isWorkZone) {
            var workZoneStore = me.getStore('workZoneComboList');
            workZoneStore.removeAll();
            me.lookupReference('workZoneCmb').clearValue();
        }
    },

    // On Grid Data selection populate detail form
    onGridRecordSelect: function (view, selectedRecord, item, index, event) {
        var me = this;
        if (selectedRecord != undefined) {
            //Helper.showProgressWin('Loading...', 'Please wait...');
            //me.selectedGridRecord = selectedRecord;
            // Getting the current form object
            me.currentForm = me.lookupReference('minCallSetUpForm');
            // load dependent combo and record in form
            me.loadDependentComboStore(selectedRecord);
            // calling this mixin function to enable the toolbar
            // buttons like save/delete/duplicate
            me.enableButtonsOnRecordSelection(this.currentForm);
        }
    },
    populateWorkZone: function (contractType) {
        var workZoneStore = this.getStore('workZoneComboList');
        if (contractType) {
            // To populate WORK zone List based on UnionLocalId and contractType
            workZoneStore.getProxy().setExtraParams({
                'contractType': contractType,
                'unionLocalId': 0
            });
            workZoneStore.load();
        }
    },

    onContractUnionLocalSelect: function (cmb, rec, eOpts) {
        var me = this;
        me.clearComboStore(false, true, true, false);
        var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
        var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');

        if (contractUnionCmb.getValue()) {
            // To populate Contract Union Schedule List based on UnionLocalId
            contractUnionScheduleStore.getProxy().setExtraParams({
                'contractUnionId': contractUnionCmb.getValue()
            });
            contractUnionScheduleStore.load(function (records, operation, success) {
                if (success) {
                    if (contractUnionScheduleStore.getCount() == 1) {
                        var selectedRecord = contractUnionScheduleStore.getAt(0);
                        var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
                        scheduleCombo.select(selectedRecord);
                        scheduleCombo.fireEvent('select', scheduleCombo, selectedRecord);
                    }
                }
            });
        }
    },

    onContractUnionLocalScheduleSelect: function (cmb, rec, eOpts) {
        var me = this;
        me.clearComboStore(false, false, true, false);
        var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
        var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');

        if (contractUnionScheduleCmb.getValue()) {
            // To populate Contract Union Schedule Occupation List based on scheduleId
            contractUnionScheduleOccStore.getProxy().setExtraParams({
                'contractUnionScheduleId': contractUnionScheduleCmb.getValue()
            });
            contractUnionScheduleOccStore.load(function (records, operation, success) {
                if (success) {
                    if (contractUnionScheduleOccStore.getCount() == 1) {
                        var selectedRecord = contractUnionScheduleOccStore.getAt(0);
                        var occupationCombo = me.lookupReference('scheduleOccupationCmb');
                        occupationCombo.select(selectedRecord);
                        occupationCombo.fireEvent('select', occupationCombo, selectedRecord);
                    }
                }
            });
        }
    },
    loadDependentComboStore: function (selectedRecord) {
        var me = this;
        var unionLocalStore = me.getStore('contractUnionComboListByContractId');
        if (selectedRecord.get('contractId') >= 0) {
            unionLocalStore.getProxy().setExtraParams({
                'contractId': selectedRecord.get('contractId')
            });
            unionLocalStore.load(function (records, operation, success) {
                if (success) {
                    if (selectedRecord.get('contractUnionId') >= 0) {
                        var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
                        contractUnionScheduleStore.getProxy().setExtraParams({
                            'contractUnionId': selectedRecord.get('contractUnionId')
                        });
                        contractUnionScheduleStore.load(function (records, operation, success) {
                            if (success) {
                                if (selectedRecord.get('contractUnionScheduleId') >= 0) {
                                    var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
                                    contractUnionScheduleOccStore.getProxy().setExtraParams({
                                        'contractUnionScheduleId': selectedRecord.get('contractUnionScheduleId')
                                    });
                                    contractUnionScheduleOccStore.load(function (records, operation, success) {
                                        if (success) {
                                            // load form data
                                            me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
                                            Ext.MessageBox.hide();
                                        }
                                    });

                                } else {
                                    // load form data
                                    me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
                                    Ext.MessageBox.hide();
                                }
                            }
                        });
                    } else {
                        // load form data
                        me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
                        Ext.MessageBox.hide();
                    }
                }
            });
        } else {
            // load form data
            me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
            Ext.MessageBox.hide();
        }
    },

    // Refreshing the grid data
    onRefreshBtnClick: function (btn) {
        var me = this;
        me.loadMincallSetupList(false);
        me.reloadGrid(me.lookupReference('minCallSetUpGrid'), me.lookupReference('minCallSetUpForm'));
    },

    // Saving/Updating the form
    onSaveBtnClick: function (btn) {
        var me = this;
        me.currentForm = me.lookupReference('minCallSetUpForm');
        me.currentGrid = me.lookupReference('minCallSetUpGrid');
        var contractCmb = me.lookupReference('mincalsetupContractNameCmb');
        var formFieldValues = me.currentForm.getValues();
        formFieldValues.contractId = contractCmb.getValue();
        formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
        var minCallHours = me.lookupReference('minimumCallHours') ? parseFloat(me.lookupReference('minimumCallHours').getValue() || 0) : 0;
        var minCall = me.lookupReference('minCall') ? parseFloat(me.lookupReference('minCall').getValue() || 0) : 0;
        var workHoursMoreThan = me.lookupReference('workHoursMoreThan') ? parseFloat(me.lookupReference('workHoursMoreThan').getValue() || 0) : 0;
        if (workHoursMoreThan > 0 && minCall <= 0) {
            Helper.showMessage('Error', 'Min Call is required when Work Hours More Than is greater than 0.', null, Ext.MessageBox.ERROR);
            return;
        } else if (minCall > 0 && workHoursMoreThan <= 0) {
            Helper.showMessage('Error', 'Work Hours More Than is required when Min Call is greater than 0.', null, Ext.MessageBox.ERROR);
            return;
        } else if (minCallHours > 0 && workHoursMoreThan > 0 && (minCall <= minCallHours)) {
            Helper.showMessage('Error', 'Min Call must be greater than Minimum Call Hours.', null, Ext.MessageBox.ERROR);
            return;
        }
        if (this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
            formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
            formFieldValues.scheduleCode = this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleCode');
        }
        formFieldValues.budget = me.lookupReference('budgetCmb').getRawValue();
        formFieldValues.projectCategory = me.lookupReference('projectCategoryCmb').getRawValue();
        formFieldValues.projectSpecialRule = me.lookupReference('projectSpecialRuleCmb').getRawValue();

        if (me.lookupReference('occupationCodeCmb').getSelectedRecord()) {
            formFieldValues.occupationCode = me.lookupReference('occupationCodeCmb').getSelectedRecord().get('occupationCode');
        } else {
            formFieldValues.occupationCode = "";
        }
        if (me.currentForm.isValid()) {
            if (formFieldValues.minimumCallSetupId != null && formFieldValues.minimumCallSetupId != '') { // update the record
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
            } else { // new record saving
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
            }
        }
    },
    /* used this viewmodel initialization function to disable the save button when viewmodel is initializing */
    initViewModel: function (viewModel) {
        var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
        if (saveBtn != undefined)
            saveBtn.setDisabled(true);
    },
    onDeleteBtnClick: function (btn) {
        var me = this;
        me.currentForm = me.lookupReference('minCallSetUpForm');
        me.currentGrid = me.lookupReference('minCallSetUpGrid');
        var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
        var deleteList = [];
        for (var i = 0; i < formFieldValues.length; i++) {
            var dltList = {};
            dltList.minimumCallSetupId = formFieldValues[i].get('minimumCallSetupId');
            dltList.deleted = 1;
            deleteList.push(dltList);
        }

        try {
            Ext.Msg.show({
                title: 'Delete Record',
                message: 'Are you sure want to delete selected Records?',
                buttons: Ext.Msg.YESNO,
                fn: function (btn) {
                    if (btn === 'yes') {
                        Helper.showProgressWin('Deleting Records...', 'Please wait...');
                        me.deleteMinCallSetuprecords(deleteList);
                    } else {
                        return;
                    }
                }
            });
        } catch (ex) {
            Ext.MessageBox.hide();
            Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
        }
    },
    deleteMinCallSetuprecords: function (formFieldValues) {
        var me = this;
        Ext.Ajax.setTimeout(600000);
        Ext.Ajax.request({
            url: 'contractUnionScheduleOccupationController/deleteMinCallSetup',
            timeout: 600000, // 120 seconds
            method: 'POST',
            jsonData: formFieldValues,
            success: function (response) {
                Ext.Msg.alert('Success', response.responseText);
                me.onRefreshBtnClick();
            },
            failure: function (response) {
                Ext.MessageBox.hide();
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });
    }
});
