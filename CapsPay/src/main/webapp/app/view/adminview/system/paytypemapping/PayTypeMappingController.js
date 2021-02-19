/**
 * view controller of system's PayTypeMapping view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-paytypemapping-viewctrl',

	onWorkStatusSelect : function(cmb, rec, eOpts) {
		var me = this;
		var workStatusDescCmb = me.lookupReference('workStatusDescCmb');
		var workStatusListByDistinctStatusStore = me.getStore('WorkStatusListByDistinctStatus');

		if (workStatusDescCmb.getValue()) {
			// To populate Work Status List
			workStatusListByDistinctStatusStore.getProxy().setExtraParams({
				'workStatusId' : workStatusDescCmb.getValue()
			});
			workStatusListByDistinctStatusStore.load();
		}
	},
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(true, true, true);
		var contractNameCmb = me.lookupReference('contractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');

		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true);
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');

		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
		}
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true);
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');

		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load();
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.clearComboStore(true, true, true);
		me.reloadGrid(me.lookupReference('payTypeMappingGrid'), me.lookupReference('payTypeMappingForm'));
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.clearComboStore(true, true, true);
		me.resetFormFields(me.lookupReference('payTypeMappingForm'));
	},
	clearComboStore : function(isUnion, isSchedule, isOccCode) {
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
			me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('payTypeMappingForm');
		me.currentGrid = me.lookupReference('payTypeMappingGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractName = me.lookupReference('contractNameCmb').getRawValue();
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
		if (me.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord()) {
			formFieldValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord().get('occupationCode');
		}

		if (me.currentForm.isValid()) {
			if (formFieldValues.grossMappingId != null && formFieldValues.grossMappingId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			// Getting the current form object
			me.currentForm = me.lookupReference('payTypeMappingForm');
			// load dependent combo and record in form
			me.loadDependentComboStore(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	loadDependentComboStore : function(selectedRecord) {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (selectedRecord.get('contractId') >= 0) {
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : selectedRecord.get('contractId')
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (selectedRecord.get('contractUnionId') >= 0) {
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						contractUnionScheduleStore.getProxy().setExtraParams({
							'contractUnionId' : selectedRecord.get('contractUnionId')
						});
						contractUnionScheduleStore.load(function(records, operation, success) {
							if (success) {
								if (selectedRecord.get('contractUnionScheduleId') >= 0) {
									var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
									contractUnionScheduleOccStore.getProxy().setExtraParams({
										'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')
									});
									contractUnionScheduleOccStore.load(function(records, operation, success) {
										if (success) {
											// load form data
											me.lookupReference('payTypeMappingForm').loadRecord(selectedRecord);
											Ext.MessageBox.hide();
										}
									});

								} else {
									// load form data
									me.lookupReference('payTypeMappingForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('payTypeMappingForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('payTypeMappingForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},

	/* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000, // 120 seconds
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
									me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									me.clearComboStore(true, true, true);
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
				//	Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
});
