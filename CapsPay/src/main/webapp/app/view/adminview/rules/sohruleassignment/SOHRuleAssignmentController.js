Ext.define('CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sohruleassignment-viewctrl',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('sohRuleAssignmentForm'));
		me.loadSOHRuleList(true);
	},

	loadSOHRuleList : function(isGridListReload) {
		var me = this;
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = me.lookupReference('contractComboForSOHRuleAssignment');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		var sohRuleAssignmentStore = me.getStore('sohRuleAssignmentList');

		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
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
				sohRuleAssignmentStore.removeAll();
				sohRuleAssignmentStore.getProxy().setExtraParams({
					'contractId' : contractNameCmb.getValue()
				});
				sohRuleAssignmentStore.load();
			}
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

	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');

		if (contractUnionCmb.getValue()) {
			var contractNameCmb = me.lookupReference('contractComboForSOHRuleAssignment');
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records, operation, success) {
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

	onContractUnionLocalBlur : function() {
		var me = this;
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		if (contractUnionCmb == '' || contractUnionCmb.length < 1) {
			me.clearComboStore(false, true, true, false);
			var contractNameCmb = me.lookupReference('contractComboForSOHRuleAssignment');
		}
	},

	onContractUnionLocalScheduleBlur : function() {
		var me = this;
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
		if (contractUnionScheduleCmb == '' || contractUnionScheduleCmb.length < 1) {
			me.clearComboStore(false, false, true, false);
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true, false);
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');

		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load(function(records, operation, success) {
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
						// To populate Holiday Combo based on contractID and unionId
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
											me.lookupReference('sohRuleAssignmentForm').loadRecord(selectedRecord);
											Ext.MessageBox.hide();
										}
									});
								} else {
									// load form data
									me.lookupReference('sohRuleAssignmentForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('sohRuleAssignmentForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('sohRuleAssignmentForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('sohRuleAssignmentGrid'), me.lookupReference('sohRuleAssignmentForm'));
		me.loadSOHRuleList(false);
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.loadSOHRuleList(false);
		me.resetFormFields(me.lookupReference('sohRuleAssignmentForm'));
	},

	clearComboStore : function(isUnion, isSchedule, isOccCode, isWorkZone) {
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
			me.lookupReference('scheduleOccupationCmb').clearValue();
		}
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			me.selectedGridRecord = selectedRecord;
			// Getting the current form object
			me.currentForm = me.lookupReference('sohRuleAssignmentForm');
			// load dependent combo and record in form
			me.loadDependentComboStore(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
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
									me.loadSOHRuleList(true);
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
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('sohRuleAssignmentForm');
		me.currentGrid = me.lookupReference('sohRuleAssignmentGrid');

		var contractId = me.lookupReference('contractComboForSOHRuleAssignment').getValue();
		var formFieldValues = me.currentForm.getValues();

		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		if (me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
			formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
		} else {
			formFieldValues.scheduleName = "";
		}
		formFieldValues.occupationCode = me.lookupReference('scheduleOccupationCmb').getRawValue();
		formFieldValues.ruleName = me.lookupReference('sohRuleCmb').getRawValue();
		formFieldValues.contractId = contractId;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (formFieldValues.sohRuleAssignmentId != null && formFieldValues.sohRuleAssignmentId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	isValidContent : function() {
		var me = this;
		if (me.lookupReference('scheduleOccupationCmb').getRawValue().trim().length > 0) {
			if ((me.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (me.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
				Helper.showMessage('Error', 'If you select an occ code, you must select both the union and schedule before saving.', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},

	// used this viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
	}
});