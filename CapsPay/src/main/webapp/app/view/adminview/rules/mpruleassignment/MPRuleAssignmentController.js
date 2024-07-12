/*
 * Meal Penalty rule assignment  view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mpruleassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onMpRuleSelect : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord())
			me.lookupReference('dspDescription').setValue(field.getSelectedRecord().get('description'));
	},

	onContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('mpRuleAssignmentForm'));
		me.loadMealPenaltyRuleList(true);
	},

	loadMealPenaltyRuleList : function(isGridListReload) {
		var me = this;
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = me.lookupReference('contractComboForMPRuleAssignment');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		var store = me.getStore('assignedMPRulesList');

		if (contractNameCmb.getValue()) {
			var me = this;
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
				store.removeAll();
				store.getProxy().setExtraParams({
					'contractId' : contractNameCmb.getValue()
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

	populateWorkZone : function(contractType) {
		var me = this;
		var workZoneStore = me.getStore('workZoneComboList');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractType,
				'unionLocalId' : 0
			});
			workZoneStore.load();
		}
	},

	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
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
						var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select', scheduleCombo, selectedRecord);
					}
				}
			});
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
			// contractUnionScheduleOccStore.load();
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

	onContractUnionLocalBlur : function() {
		var me = this;
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		if (contractUnionCmb == '' || contractUnionCmb.length < 1) {
			me.clearComboStore(false, true, true, false);
		}
	},

	onContractUnionLocalScheduleBlur : function() {
		var me = this;
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
		if (contractUnionScheduleCmb == '' || contractUnionScheduleCmb.length < 1) {
			me.clearComboStore(false, false, true, false);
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
											me.lookupReference('mpRuleAssignmentForm').loadRecord(selectedRecord);
											Helper.checkUnionExistsOrNot('contractUnionId', selectedRecord.get('contractUnionId'), 'contractUnoinLocalCmb', unionLocalStore, me);
											Ext.MessageBox.hide();
										}
									});

								} else {
									// load form data
									me.lookupReference('mpRuleAssignmentForm').loadRecord(selectedRecord);
									Helper.checkUnionExistsOrNot('contractUnionId', selectedRecord.get('contractUnionId'), 'contractUnoinLocalCmb', unionLocalStore, me);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('mpRuleAssignmentForm').loadRecord(selectedRecord);
						Helper.checkUnionExistsOrNot('contractUnionId', selectedRecord.get('contractUnionId'), 'contractUnoinLocalCmb', unionLocalStore, me);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('mpRuleAssignmentForm').loadRecord(selectedRecord);
			Helper.checkUnionExistsOrNot('contractUnionId', selectedRecord.get('contractUnionId'), 'contractUnoinLocalCmb', unionLocalStore, me);
			Ext.MessageBox.hide();
		}
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.loadMealPenaltyRuleList(true);
		me.reloadGrid(me.lookupReference('mpRuleAssignmentGrid'), me.lookupReference('mpRuleAssignmentForm'));
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.loadMealPenaltyRuleList(false);
		me.resetFormFields(me.lookupReference('mpRuleAssignmentForm'));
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
		if (isWorkZone) {
			var workZoneStore = me.getStore('workZoneComboList');
			workZoneStore.removeAll();
			me.lookupReference('workZoneCmb').clearValue();
		}
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Helper.showProgressWin('Loading...', 'Please wait...');
			//me.selectedGridRecord = selectedRecord;
			// Getting the current form object
			me.currentForm = me.lookupReference('mpRuleAssignmentForm');
			// load dependent combo and record in form
			me.loadDependentComboStore(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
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
									me.loadMealPenaltyRuleList(false);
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('mpRuleAssignmentForm');
		me.currentGrid = me.lookupReference('mpRuleAssignmentGrid');

		var contractId = me.lookupReference('contractComboForMPRuleAssignment').getValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractId;
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.budget = me.lookupReference('budgetCmb').getRawValue();
		formFieldValues.projectCategory = me.lookupReference('projectCategoryCmb').getRawValue();
		formFieldValues.projectSpecialRule = me.lookupReference('projectSpecialRuleCmb').getRawValue();
		if (me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
			formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
		} else {
			formFieldValues.scheduleName = "";
		}
		formFieldValues.occupationCode = me.lookupReference('scheduleOccupationCmb').getRawValue();
		formFieldValues.mpName = me.lookupReference('mpRuleCmb').getRawValue();
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (formFieldValues.mealPenaltyAssignmentId != null && formFieldValues.mealPenaltyAssignmentId != '') {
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

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		/*
		 * if (refreshBtn != undefined) { refreshBtn.setDisabled(true); }
		 */
	},
	onDeleteBtnClick: function(btn){
				var me = this;
					me.currentForm = me.lookupReference('mpRuleAssignmentForm');
					me.currentGrid = me.lookupReference('mpRuleAssignmentGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.mealPenaltyAssignmentId=formFieldValues[i].get('mealPenaltyAssignmentId');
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
											me.deleteMprecords(deleteList);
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
	deleteMprecords :  function(formFieldValues) {
					var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'mpRulesAssignmentController/deleteMpRuleAssignment',//service
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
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

	onMPRuleDayTypeSelect : function(cmb, rec, eOpts) {
		var me = this;
		var workStatusStore = me.getStore('dayTypeStatusMPRuleComboList');
		workStatusStore.removeAll();
		me.lookupReference('workStatusDescriptionCmb').clearValue();
		var contractNameCmb = me.lookupReference('contractComboForMPRuleAssignment');
		var dayTypeCmb = me.lookupReference('dayTypeCmb');
		var selectedRecord=contractNameCmb.getSelectedRecord();
		var contractType='';
		if(selectedRecord!=undefined){
			contractType=selectedRecord.get('contractType');
		}
			// To populate WORK zone List based on UnionLocalId and contractType
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractType,
				'workStatus' : dayTypeCmb.getValue()
			});
			workStatusStore.load();
	}
	
});
