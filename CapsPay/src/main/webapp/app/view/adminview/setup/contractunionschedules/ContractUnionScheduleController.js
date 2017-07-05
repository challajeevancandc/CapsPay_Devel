/**
 * view controller of setup's contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-contractunionschedule-viewctrl',

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionScheduleForm');
		me.currentGrid = me.lookupReference('contractUnionScheduleGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractUnionId = me.lookupReference('unionLocalCombo').getValue();
		formFieldValues.timeCardType = me.lookupReference('timecardTypeCmb').getRawValue();
		if (me.currentForm.isValid()
				&& me.isContractUnionScheduleValid(me.lookupReference('nfGuaranteeHrs'), me.lookupReference('cbHideGuaranteeHrs'), me.lookupReference('cbOnCallInd'), me.lookupReference('cbPaySameAsNonExempt'), me.lookupReference('cbPayGoldOTOnly'), me.lookupReference('cbPayMP'), 
						me.lookupReference('cbPayNP'), me.lookupReference('cbPayRV'), me.lookupReference('cbPayLD'), me.lookupReference('cbVenueMaintCostcodeTime'), me.lookupReference('venueMaintCostcodeValue'))) {
			if (formFieldValues.contractUnionScheduleId != null && formFieldValues.contractUnionScheduleId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
								}
								me.setDefaultValues();
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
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
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('contractUnionScheduleGrid'), me.lookupReference('contractUnionScheduleForm'));
		me.setDefaultValues();
	},
	
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('contractUnionScheduleForm'));
		me.setDefaultValues();
	},
	
	setDefaultValues : function() {
		var me = this;
		var contractUnionCmb = me.lookupReference('unionLocalCombo');
		if (contractUnionCmb.getSelectedRecord() != null) {
			me.lookupReference('cbpayPremiumOT').setValue(contractUnionCmb.getSelectedRecord().get('isAllowOtPremium'));
		}
	},

	isContractUnionScheduleValid : function(nfGuaranteeHrs, cbHideGuaranteeHrs, cbOnCallInd, cbPaySameAsNonExempt, cbPayGoldOTOnly, cbPayMP, cbPayNP, cbPayRV, cbPayLD, cbVenueMaintCostcodeTime, venueMaintCostcodeValue) {
		if (nfGuaranteeHrs.getValue() < 1.0 && cbHideGuaranteeHrs.getValue()) {
			Helper.showMessage('Error', 'If you set "Hide Guarantee Hrs", you must enter "Guarantee Hrs"', null, Ext.MessageBox.ERROR);
			nfGuaranteeHrs.focus();
			return false;
		}
		if (cbOnCallInd.getValue()) {
			if (cbPaySameAsNonExempt.getValue() && (cbPayGoldOTOnly.getValue() || cbPayMP.getValue() || cbPayNP.getValue() || cbPayRV.getValue() || cbPayLD.getValue())) {
				Helper.showMessage('Error', 'Pay Same as Non Exempt is mutually exclusive with all other On Call options', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (venueMaintCostcodeValue.getValue()) {
			if (venueMaintCostcodeValue.getValue().length <= 0) {
				Helper.showMessage('Error', 'Venue Maint Costcode Value must be entered', null, Ext.MessageBox.ERROR);
				venueMaintCostcodeValue.focus();
				return false;
			}
		}
		return true;
	},
	onCallIndChange : function(field) {
		var me = this;
		if (field.getValue()) {
			me.lookupReference('cbPaySameAsNonExempt').enable();
			me.lookupReference('cbPayGoldOTOnly').enable();
			me.lookupReference('cbPayMP').enable();
			me.lookupReference('cbPayNP').enable();
			me.lookupReference('cbPayRV').enable();
			me.lookupReference('cbPayLD').enable();
		} else {
			me.lookupReference('cbPaySameAsNonExempt').disable();
			me.lookupReference('cbPaySameAsNonExempt').setValue(false);
			me.lookupReference('cbPayGoldOTOnly').disable();
			me.lookupReference('cbPayGoldOTOnly').setValue(false);
			me.lookupReference('cbPayMP').disable();
			me.lookupReference('cbPayMP').setValue(false);
			me.lookupReference('cbPayNP').disable();
			me.lookupReference('cbPayNP').setValue(false);
			me.lookupReference('cbPayRV').disable();
			me.lookupReference('cbPayRV').setValue(false);
			me.lookupReference('cbPayLD').disable();
			me.lookupReference('cbPayLD').setValue("");
		}

	},
	// Based on combo slection some checkbox is enable and disabled
	onTimeCardTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var timeCardType = cmb.getValue();
		if (timeCardType == 'VENUE') {
			me.lookupReference('cbVenueHighTime').enable();
			me.lookupReference('cbVenueRiggingTime').enable();
			me.lookupReference('cbVenueConstTime').enable();
			me.lookupReference('cbVenueLoadingTime').enable();
			me.lookupReference('cbVenueMaintCostcodeTime').enable();
			me.lookupReference('venueMaintCostcodeValue').enable();
			me.lookupReference('cbVenueJobTitleDaySplit').enable();
		} else {
			me.lookupReference('cbVenueHighTime').disable();
			me.lookupReference('cbVenueHighTime').setValue(false);
			me.lookupReference('cbVenueRiggingTime').disable();
			me.lookupReference('cbVenueRiggingTime').setValue(false);
			me.lookupReference('cbVenueConstTime').disable();
			me.lookupReference('cbVenueConstTime').setValue(false);
			me.lookupReference('cbVenueLoadingTime').disable();
			me.lookupReference('cbVenueLoadingTime').setValue(false);
			me.lookupReference('cbVenueMaintCostcodeTime').disable();
			me.lookupReference('cbVenueMaintCostcodeTime').setValue(false);
			me.lookupReference('venueMaintCostcodeValue').disable();
			me.lookupReference('venueMaintCostcodeValue').setValue("");
			me.lookupReference('cbVenueJobTitleDaySplit').disable();
			me.lookupReference('cbVenueJobTitleDaySplit').setValue(false);
		}
	},

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = me.lookupReference('contractNameCombo');
		var unionLocalStore = me.getStore('setupContractUnionLocals');
		unionLocalStore.removeAll();
		me.lookupReference('unionLocalCombo').clearValue();
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					// clear store of grid
					me.getStore('setupContractUnionSchedules').removeAll();
					// reset form value
					me.lookupReference('contractUnionScheduleForm').reset();
					if (unionLocalStore.getCount() == 1) {
						var selectedRecord = unionLocalStore.getAt(0);
						var contractUnionCombo = me.lookupReference('unionLocalCombo');
						contractUnionCombo.select(selectedRecord);
						contractUnionCombo.fireEvent('select', contractUnionCombo, selectedRecord);
					}
				}
			});
		}
	},
	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractUnionCmb = me.lookupReference('unionLocalCombo');
		var contractUnionScheduleStore = me.getStore('setupContractUnionSchedules');
		// clear store of grid
		contractUnionScheduleStore.removeAll();
		// reset form value
		me.lookupReference('contractUnionScheduleForm').reset();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
			if (contractUnionCmb.getSelectedRecord() != null) {
				me.lookupReference('cbpayPremiumOT').setValue(contractUnionCmb.getSelectedRecord().get('isAllowOtPremium'));
			}
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},
	// used me viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
