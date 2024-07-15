/**
 * Admin's setup - Contract Union Schedule Occupation detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindow'],
	alias : 'controller.setup-contractunionscheduleoccupation-viewctrl',
	defaultScheduleValues : {
		guaranteeDays : 0,
		distantGuaranteeDays : 0,
		guaranteeHours : 0,
		distantGuaranteeHours : 0,
		isCalcProdFee : 0
	},
	onContractSelect : function(cmb, rec, eOpts) {
		// reset the view fields
		var me = this;
		me.clearComboStore(true, true, true, true);
		me.onClearBtnClick();
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (unionLocalStore.getCount() == 1) {
						// me.lookupReference('gridContractUnoinLocalCmb').select(unionLocalStore.getAt(0));
						var selectedRecord = unionLocalStore.getAt(0);
						var contractUnionCombo = me.lookupReference('gridContractUnoinLocalCmb');
						contractUnionCombo.select(selectedRecord);
						contractUnionCombo.fireEvent('select', contractUnionCombo, selectedRecord);
					}
				}
			});
			me.populateWcType(cmb.getSelectedRecord().get('contractType'));
		}
	},

	/*
	 * clearComboStore : function() { var me = this; var contractUnionScheduleOccupationStore = me.getStore('setupContractUnionScheduleOccupationList'); contractUnionScheduleOccupationStore.removeAll(); var unionLocalStore = me.getStore('contractUnionComboListByContractId');
	 * unionLocalStore.removeAll(); me.lookupReference('gridContractUnoinLocalCmb').clearValue(); //me.lookupReference('contractUnoinLocalCmb').setValue(''); var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId'); contractUnionScheduleStore.removeAll();
	 * me.lookupReference('contractUnionScheduleCombo').clearValue(); var wcTypeStore = me.getStore('wcTypeComboList'); wcTypeStore.removeAll(); me.lookupReference('workersCompensationTypeCombo').clearValue(); },
	 */

	clearComboStore : function(isUnion, isSchedule, isGridListReload, isWorkersCompensation) {
		var me = this;
		me.lookupReference('contractUnionScheduleOccupationForm').reset();
		if (isUnion) {
			var unionLocalStore = me.getStore('contractUnionComboListByContractId');
			unionLocalStore.removeAll();
			me.lookupReference('gridContractUnoinLocalCmb').clearValue();
		}
		if (isSchedule) {
			var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
			contractUnionScheduleStore.removeAll();
			me.lookupReference('contractUnionScheduleCombo').clearValue();
		}
		if (isGridListReload) {
			var store = me.getStore('setupContractUnionScheduleOccupationList');
			store.removeAll();
		}

		if (isWorkersCompensation) {
			var wcTypeStore = me.getStore('wcTypeComboList');
			wcTypeStore.removeAll();
			me.lookupReference('workersCompensationTypeCombo').clearValue();
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractUnionScheduleOccupationForm').reset();
		// load default schedule values
		me.lookupReference('guaranteeDaysField').setValue(me.defaultScheduleValues.guaranteeDays);
		me.lookupReference('distantGuaranteeDaysField').setValue(me.defaultScheduleValues.distantGuaranteeDays);
		me.lookupReference('guaranteeHoursField').setValue(me.defaultScheduleValues.guaranteeHours);
		me.lookupReference('distantGuaranteeHoursField').setValue(me.defaultScheduleValues.distantGuaranteeHours);
		me.lookupReference('calcProdFeeField').setValue(me.defaultScheduleValues.isCalcProdFee);
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractUnionScheduleOccupationForm').reset();
		me.refreshCombosInView();
		var contractUnionScheduleId = me.lookupReference('contractUnionScheduleCombo').getValue();
		if (contractUnionScheduleId) {
			me.lookupReference('contractUnionScheduleOccupationGrid').getStore().reload();
		}
		me.lookupReference('contractUnionScheduleOccupationGrid').getStore().clearFilter();
		// load default schedule values
		me.lookupReference('guaranteeDaysField').setValue(me.defaultScheduleValues.guaranteeDays);
		me.lookupReference('distantGuaranteeDaysField').setValue(me.defaultScheduleValues.distantGuaranteeDays);
		me.lookupReference('guaranteeHoursField').setValue(me.defaultScheduleValues.guaranteeHours);
		me.lookupReference('distantGuaranteeHoursField').setValue(me.defaultScheduleValues.distantGuaranteeHours);
		me.lookupReference('calcProdFeeField').setValue(me.defaultScheduleValues.isCalcProdFee);
	},

	populateWcType : function(contractType) {
		// var contractType = this.lookupReference('dspContractType');
		var wcTypeStore = this.getStore('wcTypeComboList');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			wcTypeStore.getProxy().setExtraParams({
				'contractType' : contractType
			});
			wcTypeStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = me.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var contractUnionScheduleCombo = me.lookupReference('contractUnionScheduleCombo');
						contractUnionScheduleCombo.select(selectedRecord);
						contractUnionScheduleCombo.fireEvent('select', contractUnionScheduleCombo, selectedRecord);
					}
				}
			});
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, record, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true, false);
		// set default value in form
		me.setDefaultValue(record);
		// populate contract union schedule occupation list
		me.loadContractUnionScheduleOccupationList();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	setDefaultValue : function(record) {
		var me = this;
		if (record.get('guaranteeDays') != undefined && record.get('guaranteeDays').toString().length > 0) {
			me.lookupReference('guaranteeDaysField').setValue(record.get('guaranteeDays'));
			me.lookupReference('distantGuaranteeDaysField').setValue(record.get('distantGuaranteeDays'));
			me.defaultScheduleValues.guaranteeDays = (record.get('guaranteeDays') != null) ? record.get('guaranteeDays') : 0;
			me.defaultScheduleValues.distantGuaranteeDays = (record.get('distantGuaranteeDays') != null) ? record.get('distantGuaranteeDays') : 0;
		}
		if (record.get('guaranteeHours') != undefined && record.get('guaranteeHours').toString().length > 0) {
			me.lookupReference('guaranteeHoursField').setValue(record.get('guaranteeHours'));
			me.lookupReference('distantGuaranteeHoursField').setValue(record.get('distantGuaranteeHours'));
			me.defaultScheduleValues.guaranteeHours = (record.get('guaranteeHours') != null) ? record.get('guaranteeHours') : 0;
			me.defaultScheduleValues.distantGuaranteeHours = (record.get('distantGuaranteeHours') != null) ? record.get('distantGuaranteeHours') : 0;
		}
		if (record.get('isPayProdFee') != undefined && record.get('isPayProdFee').toString().length > 0) {
			if (record.get('isPayProdFee') == 1) {
				me.lookupReference('calcProdFeeField').setValue(true);
				me.lookupReference('calcProdFeeField').enable();
				me.defaultScheduleValues.isCalcProdFee = 1;
			} else {
				me.lookupReference('calcProdFeeField').setValue(false);
				me.lookupReference('calcProdFeeField').disable();
				me.defaultScheduleValues.isCalcProdFee = 0;
			}
		} else {
			me.lookupReference('calcProdFeeField').setValue(false);
			me.lookupReference('calcProdFeeField').disable();
			me.defaultScheduleValues.isCalcProdFee = 0;
		}
	},

	onCalcProdFeeChange : function(field, newValue, oldValue) {
		var me = this;
		if (field.getValue()) {
			me.lookupReference('calcProdFeeField').enable();
		} else {
			me.lookupReference('calcProdFeeField').disable();
		}
	},	

	loadContractUnionScheduleOccupationList : function() {
		var me = this;
		var contractUnionScheduleId = me.lookupReference('contractUnionScheduleCombo').getValue();
		var isActive = me.lookupReference('isActiveCheckBox').getValue() ? 1 : 0;
		var contractUnionScheduleOccupationStore = me.getStore('setupContractUnionScheduleOccupationList');
		contractUnionScheduleOccupationStore.removeAll();
		if (contractUnionScheduleId) {
			contractUnionScheduleOccupationStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleId,
				'isActive' : isActive
			});
			contractUnionScheduleOccupationStore.load();
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionScheduleOccupationForm');
		me.currentGrid = me.lookupReference('contractUnionScheduleOccupationGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractUnionScheduleId = me.lookupReference('contractUnionScheduleCombo').getValue();
		// Mixin - function to save the form
		if (me.currentForm.isValid() && me.isValidContent()) {			
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
		me.removedependentTabs();
	},
	isValidContent : function() {
		if (this.lookupReference('contractUnionScheduleCombo').getValue() == null) {
			Helper.showMessage('Error', 'You must select schedule before saving.', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	openOccupationCodeSearchWin : function(btn) {
		// open cost code search window
		var me = this;
		var occupationCodeSearchWindow = Ext.create('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindow');
		var occupationCodeSearchViewController = occupationCodeSearchWindow.getController();
		if (me.lookupReference('txtOccupationCode').getValue()) {
			if (me.lookupReference('txtOccupationCode').getValue().trim() != '') {
				occupationCodeSearchViewController.lookupReference('txtOccupationCode').setValue(me.lookupReference('txtOccupationCode').getValue());
				var occupation = occupationCodeSearchViewController.lookupReference('occupationCodeSearchableFieldCmb').getValue();
				var occupationCodeSearchStore = occupationCodeSearchViewController.getStore('occupationCodeSearchList');
				occupationCodeSearchStore.getProxy().setExtraParams({
					'occupationType' : occupation,
					'occupationCode' : me.lookupReference('txtOccupationCode').getValue().trim()
				});
				occupationCodeSearchStore.load(function(records, operation, success) {
					if (success) {
						if (occupationCodeSearchStore.getCount() == 0) {
							Helper.showMessage('Error', 'No Occupation found for this criteria.', null, Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
		// pass parent controller to pop up window
		occupationCodeSearchViewController.parentViewController = me;
	},
	onDeleteBtnClick: function(btn){
				var me = this;
					me.currentForm = me.lookupReference('contractUnionScheduleOccupationForm');
					me.currentGrid = me.lookupReference('contractUnionScheduleOccupationGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.contractUnionScheduleOccupationId=formFieldValues[i].get('contractUnionScheduleOccupationId');
			dltList.updateUser=formFieldValues[i].get('updateUser');
			dltList.updateCount=formFieldValues[i].get('updateCount');
			dltList.deleted=1;
			deleteList.push(dltList);
		}

			try {Ext.Msg.show({
								title : 'Delete Record',
								message : 'Are you sure want to delete selected Records?',
								buttons : Ext.Msg.YESNO,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Deleting Records...', 'Please wait...');
											me.deleteContractUnionScheduleOccrecords(deleteList);
									}else{
									return;
								}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	},
	deleteContractUnionScheduleOccrecords :  function(formFieldValues) {
					var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'contractUnionScheduleOccupationController/deleteContractUnionScheduleOccupation',
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				me.removedependentTabs();
				Ext.Msg.alert('Success', response.responseText);
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	removedependentTabs : function(){
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var clientNotAllowedTitles = Ext.ComponentQuery.query('setup-clientnotallowedtitles', tabPanel)[0];
		if(clientNotAllowedTitles != undefined){
			tabPanel.remove(clientNotAllowedTitles);
		}
	}
});
