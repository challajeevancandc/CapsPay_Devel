/**
 * 
 */


Ext.define('CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesController', {
	extend: 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.setup-ClientNotAllowedTitles-viewctrl',
	defaultScheduleValues: {
		guaranteeDays: 0,
		distantGuaranteeDays: 0,
		guaranteeHours: 0,
		distantGuaranteeHours: 0,
		isCalcProdFee: 0,
		clientId: 0
	},
	onContractSelect: function(cmb, rec, eOpts) {
		// reset the view fields
		var me = this;
		me.clearComboStore(true, true, true);
		//	me.onClearBtnClick();
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId': contractNameCmb.getValue()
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
			//me.populateWcType(cmb.getSelectedRecord().get('contractType'));
		}
	},
	/*
	 * clearComboStore : function() { var me = this; var contractUnionScheduleOccupationStore = me.getStore('setupContractUnionScheduleOccupationList'); contractUnionScheduleOccupationStore.removeAll(); var unionLocalStore = me.getStore('contractUnionComboListByContractId');
	 * unionLocalStore.removeAll(); me.lookupReference('gridContractUnoinLocalCmb').clearValue(); //me.lookupReference('contractUnoinLocalCmb').setValue(''); var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId'); contractUnionScheduleStore.removeAll();
	 * me.lookupReference('contractUnionScheduleCombo').clearValue(); var wcTypeStore = me.getStore('wcTypeComboList'); wcTypeStore.removeAll(); me.lookupReference('workersCompensationTypeCombo').clearValue(); },
	 */
	clearComboStore: function(isUnion, isSchedule, isGridListReload) {
		var me = this;
		me.lookupReference('clientNotAllowedTitlesForm').reset();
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
			var store = me.getStore('setupClientNotAllowedTitlesList');
			store.removeAll();
		}
	},
	onContractUnionLocalSelect: function(cmb, rec, eOpts) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionScheduleOccupationForm');
		me.clearComboStore(false, true, true);
		var contractUnionCmb = me.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId': contractUnionCmb.getValue()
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
	onContractUnionLocalScheduleSelect: function(cmb, record, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true);
		// set default value in form
		//	me.setDefaultValue(record);
		// populate contract union schedule occupation list
		me.loadContractUnionScheduleOccupationList();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
			me.lookupReference('isNotAllowedForCorp').setDisabled(true);
		}
	},
	loadContractUnionScheduleOccupationList: function(result) {
		var me = this;
		var clientNotAllowedTitlesStore = me.getStore('setupClientNotAllowedTitlesList');

		if (clientNotAllowedTitlesStore != undefined) {
			clientNotAllowedTitlesStore.removeAll();
			var paramsObject = {
				clientId: me.clientId,
				clientScheduleId: me.lookupReference('contractUnionScheduleCombo').getValue()
			};
				var me = this;
		Ext.Ajax.request({
			url: 'clientNotAllowedTitlesController/getClientNotAllowedTitlesList',
			timeout: 360000,
			method: 'GET',
			params: paramsObject,
			success: function(response) {
				try {
				me.clearComboStore(false, false, true);
					var result = Ext.decode(response.responseText);
					var clientNotAllowedTitlesStore = me.getStore('setupClientNotAllowedTitlesList');
					clientNotAllowedTitlesStore.loadData(result);
					
				}
				catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure: function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
			
		}
	},
	onGridRecordSelect: function(view, selectedRecord, item, index, event) {
		var me = this;
		me.lookupReference('isNotAllowedForCorp').setDisabled(false);
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.getView().formReference;
			// load record in form
			var value = selectedRecord.data.isNotAllowedForCorp;
			me.lookupReference('isNotAllowedForCorp').setValue(value);
			//var currentRecord = Ext.create('CapsPay.model.setup.ClientNotAllowedTitles', selectedRecord);
			//me.currentForm.loadRecord(currentRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			//this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	// overriding save functionality refresh
	onSaveBtnClick: function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientNotAllowedTitlesForm');
		me.currentGrid = me.lookupReference('clientNotAllowedTitlesGrid');
		var contractCombo = me.lookupReference('gridContractNameCmb');
		var formFieldValues = me.currentGrid.getSelection()[0].data;
		formFieldValues.contractId = contractCombo.getSelection().data.contractId;
		formFieldValues.clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		//me.currentForm.getValues();
		formFieldValues.isNotAllowedForCorp = me.lookupReference('isNotAllowedForCorp').getValue() == true ? 1 : 0;
		// Mixin - function to save the form
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (formFieldValues.clientNotAllowedTitleId != null && formFieldValues.clientNotAllowedTitleId != '') { // update the record
				me.showProgressWindow('Updating, please wait...', 'Updating...');
				me.submitFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				
			} else {
				 // new record saving
				me.showProgressWindow('Saving, please wait...', 'Saving...');
				me.submitFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			
			}
		}else{
			return;
		}
		me.lookupReference('isNotAllowedForCorp').setDisabled(true);
		me.onRefreshBtnClick();
	},
	
	isValidContent: function() {
		if (this.lookupReference('contractUnionScheduleCombo').getValue() == null) {
			Helper.showMessage('Error', 'You must select schedule before saving.', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
		submitFormDetails : function(currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		var operation=Helper.CREATE_OPERATION;
		formValues.updatedBy = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url :'clientNotAllowedTitlesController/saveOrUpdateClientNotAllowedTitles',
			timeout : 6000000, // 120 seconds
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
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
										me.clearComboStore(false, false, true);
									    me.loadContractUnionScheduleOccupationList();
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									me.clearComboStore(false, false, true);
									me.loadContractUnionScheduleOccupationList();
									// me.lookupReference(me.getView().gridReference).reload();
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
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},onRefreshBtnClick : function(btn) {
		var me = this;
		me.loadContractUnionScheduleOccupationList();
	},
	/*	onRefreshBtnClick : function(btn) {
			
		var me = this;
		me.lookupReference('clientNotAllowedTitlesForm').reset();
		me.refreshCombosInView();
		me.lookupReference('clientNotAllowedTitlesGrid').getStore().removeAll();
		me.lookupReference('clientNotAllowedTitlesGrid').getStore().clearFilter();
	},*/

	initViewModel: function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined) { saveBtn.setDisabled(true); }
		var me = this;
		var contractStoreList = me.getStore('getContractList');
		contractStoreList.getProxy().setExtraParams({
			'clientId': Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue()
		});
		contractStoreList.load();
		//var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		me.clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
	}
});