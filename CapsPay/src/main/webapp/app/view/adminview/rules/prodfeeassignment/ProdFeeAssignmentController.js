/**
 * Admin's rules - Prod Fee Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-prodfeeassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	selectedGridRecord : null,
	onContractSelect : function(cmb, rec, eOpts, isGridListReload) {
		var me = this;
		me.resetFormFields(me.lookupReference('prodFeeAssignmentForm'));
		me.loadProdFeeList(true);
	},

	loadProdFeeList : function(isGridListReload) {
		var me = this;
		// clear dependent combo store
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = this.lookupReference('gridProdFeeAssignmentContractCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('prodFeeAssignmentList');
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
				store.removeAll();
				store.getProxy().setExtraParams({
					'contractId' : contractNameCmb.getValue()
				});
				store.load();
			}

			me.populateWorkZone(contractNameCmb.getSelectedRecord().get('contractType'));
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},

	populateWorkZone : function(contractType) {
		var workZoneStore = this.getStore('workZoneComboList');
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
		// clear dependent combo store
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');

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
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');

		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleOccStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleOccStore.getAt(0);
						var occupationCombo = me.lookupReference('contractUnoinScheduleOccupationCmb');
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

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			this.selectedGridRecord = selectedRecord;
			// Getting the current form object
			this.currentForm = this.lookupReference('prodFeeAssignmentForm');
			// load dependent combo and record in form
			this.loadDependentComboStore(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},

	loadDependentComboStore : function(selectedRecord) {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (selectedRecord.get('contractId')) {
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : selectedRecord.get('contractId')
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (selectedRecord.get('contractUnionId')) {
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						contractUnionScheduleStore.getProxy().setExtraParams({
							'contractUnionId' : selectedRecord.get('contractUnionId')
						});
						contractUnionScheduleStore.load(function(records, operation, success) {
							if (success) {
								if (selectedRecord.get('contractUnionScheduleId')) {
									var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
									contractUnionScheduleOccStore.getProxy().setExtraParams({
										'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')
									});
									contractUnionScheduleOccStore.load(function(records, operation, success) {
										if (success) {
											// load form data
											me.lookupReference('prodFeeAssignmentForm').loadRecord(selectedRecord);
											Ext.MessageBox.hide();
										}
									});

								} else {
									// load form data
									me.lookupReference('prodFeeAssignmentForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('prodFeeAssignmentForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('prodFeeAssignmentForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.loadProdFeeList(true);
		me.reloadGrid(me.lookupReference('prodFeeAssignmentGrid'), me.lookupReference('prodFeeAssignmentForm'));
	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference('prodFeeAssignmentForm');
		this.currentGrid = this.lookupReference('prodFeeAssignmentGrid');
		var selectedRecord = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('prodFeeAssignmentForm'));
		this.loadProdFeeList(false);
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
			me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		}
		if (isWorkZone) {
			var workZoneStore = me.getStore('workZoneComboList');
			workZoneStore.removeAll();
			me.lookupReference('workZoneCmb').clearValue();
		}
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		this.currentForm = me.lookupReference('prodFeeAssignmentForm');
		this.currentGrid = me.lookupReference('prodFeeAssignmentGrid');
		var contractNameCmb = me.lookupReference('gridProdFeeAssignmentContractCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractNameCmb.getValue();
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();

		if (me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
			formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
		} else {
			formFieldValues.scheduleName = "";
		}
		formFieldValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue();
		formFieldValues.budget = me.lookupReference('budgetCmb').getRawValue();
		formFieldValues.projectSpecialRule = me.lookupReference('specialRuleCmb').getRawValue();
		formFieldValues.projectCategory = me.lookupReference('projectCategoryCmb').getRawValue();

		if (me.currentForm.isValid()) {
			if (formFieldValues.productionFeeAssignemntId != null && formFieldValues.productionFeeAssignemntId != '') { // update the record
				me.saveFormDetails(this.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(this.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
		formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		this.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
	},

	/* common code is used to provide the delete functionality in the any form */
	deleteFormDetails : function(currentGrid, currentForm, formFieldValues) {
		if (!currentForm.isValid()) {
			return;
		}
		formFieldValues.deleted = 1;
		this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false);

	},

	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
				} else {
					return;
				}
			}

		});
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
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									me.loadProdFeeList(false);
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
	onDayTypeSelect : function(cmb, rec, eOpts) {
		// var dayTypeCmb = this.lookupReference('dayTypeCmb');
		var workStatusStore = this.getStore('dayTypeStatusComboList');
		workStatusStore.removeAll();
		this.lookupReference('workStatusDescriptionCmb').clearValue();
		var dayTypeCmb = this.lookupReference('dayTypeCmb');
		var contractType = this.lookupReference('txtContractType');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractType.getValue(),
				'workStatus' : dayTypeCmb.getValue()
			});
			workStatusStore.load();
		}
	},
	isValidContent : function() {
		if (this.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue().trim().length > 0) {
			if ((this.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (this.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
				Helper.showMessage('Error', 'If you select an occ code, you must select both the union and schedule before saving.', null, Ext.MessageBox.ERROR);
				return false;
			}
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
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
	}

});
