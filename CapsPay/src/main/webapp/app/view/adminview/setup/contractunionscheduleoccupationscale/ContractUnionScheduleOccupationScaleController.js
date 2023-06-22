/**
 * Admin's setup - Contract Union Schedule Occupation scale detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ImportContractScaleWindow'],
	alias : 'controller.setup-contractunionscheduleoccupationscale-viewctrl',

	onImportBtnClick : function(btn) {
		// import code will go here
		var me = this;
		var contractId = me.lookupReference('gridContractNameCmb').getValue();
		if (contractId != null) {
			var importWindow = Ext.create('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ImportContractScaleWindow');
			var importWindowViewController = importWindow.getController();
			importWindowViewController.lookupReference('importContractScaleGrid').getStore().removeAll();
			importWindowViewController.lookupReference('contractNameRef').setValue(me.lookupReference('gridContractNameCmb').getRawValue());
		} else {
			Helper.showMessage('Error', 'You must select Contract Name before importing.', null, Ext.MessageBox.ERROR);
		}
	},
	
	onExportBtnClick : function() {
		var me = this;
		var contractId = me.lookupReference('gridContractNameCmb').getValue();
		var paramsObject = {
			contractId : contractId,
			updateUser : Helper.getLoginUserId()
		};
		if (contractId != null) {
			me.sendAjaxRequestforExportScaleRate('contractUnionScheduleOccupationScaleController/exportScaleRates', paramsObject);
		} else {
			Helper.showMessage('Error', 'You must select Contract Name before export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforExportScaleRate : function(serviceUrl, paramsObject) {
		// var me = this;
		window.open(serviceUrl + "?contractId=" + paramsObject.contractId + "&updateUser=" + paramsObject.updateUser, "_blank");
		return;
	},
	
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(true, true, true, true);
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
						var selectedRecord = unionLocalStore.getAt(0);
						var unionCombo = me.lookupReference('gridContractUnoinLocalCmb');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select', unionCombo, selectedRecord);
					}
				}
			});
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true, true);
		var contractUnionCmb = me.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var scheduleCombo = me.lookupReference('gridContractUnoinScheduleCmb');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select', scheduleCombo, selectedRecord);
					}
				}
			});
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true, true);
		var contractUnionScheduleCmb = me.lookupReference('gridContractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		var isUseScaleOTRate = rec.get('isUseScaleOTRate');
		var isPayProdFee = rec.get('isPayProdFee');
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleOccStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleOccStore.getAt(0);
						var occupationCombo = me.lookupReference('gridContractUnoinScheduleOccCmb');
						occupationCombo.select(selectedRecord);
						occupationCombo.fireEvent('select', occupationCombo, selectedRecord);
					}
				}
			});
		}
		if ((isUseScaleOTRate != null) && (isUseScaleOTRate == 1)) {
			me.lookupReference('nfHourlyScaleOtRate').enable();
			me.lookupReference('nfDistantHourlyScaleOtRate').enable();
		} else {
			me.lookupReference('nfHourlyScaleOtRate').disable();
			me.lookupReference('nfDistantHourlyScaleOtRate').disable();
		}
		if ((isPayProdFee != null) && (isPayProdFee == 1)) {
			me.lookupReference('nfDistantScaleProdFee').enable();
			me.lookupReference('nfScaleProdFee').enable();
			me.lookupReference('cmbScaleProdFeeUnits').enable();
		} else {
			me.lookupReference('nfDistantScaleProdFee').disable();
			me.lookupReference('nfScaleProdFee').disable();
			me.lookupReference('cmbScaleProdFeeUnits').disable();
		}
	},

	onContractUnionLocalScheduleOccCodeSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, false, true);
		me.getOccupationScaleList();

		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
		/*
		 * var contractUnionScheduleOccCmb = me.lookupReference('gridContractUnoinScheduleOccCmb'); var store = me.getStore('setupContractUnionScheduleOccupationScaleList'); // populate Contract Union Schedule Occupation Scale list based upon Occ Code if (contractUnionScheduleOccCmb.getValue()) { //
		 * To populate Contract Union Schedule Occupation List based on scheduleId store.getProxy().setExtraParams({ 'contractUnionScheduleOccupationId' : contractUnionScheduleOccCmb.getValue() }); store.load();
		 *  // Searching the save button var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0]; if (saveBtn) { // enabling save button saveBtn.setDisabled(false); } }
		 */
	},
	
    onIsPresumedSalaryChange : function(field) {
		var me = this;
		if (field.getValue()) {
			me.lookupReference('presumedSalary').enable();
		} else {
			me.lookupReference('presumedSalary').disable();
		}
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractUnionScheduleOccupationScaleForm').reset();
		me.refreshCombosInView();
		me.lookupReference('contractUnionScheduleOccupationScaleGrid').getStore().clearFilter();
		me.getOccupationScaleList();
	},

	getOccupationScaleList : function() {
		var me = this;
		var contractUnionScheduleOccCmb = me.lookupReference('gridContractUnoinScheduleOccCmb');
		var store = me.getStore('setupContractUnionScheduleOccupationScaleList');
		// populate Contract Union Schedule Occupation Scale list based upon Occ Code
		if (contractUnionScheduleOccCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			store.getProxy().setExtraParams({
				'contractUnionScheduleOccupationId' : contractUnionScheduleOccCmb.getValue()
			});
			store.load();
		}
	},

	clearComboStore : function(isUnion, isSchedule, isOccCode, isGridListReload) {
		var me = this;
		me.lookupReference('contractUnionScheduleOccupationScaleForm').reset();
		if (isUnion) {
			var unionLocalStore = me.getStore('contractUnionComboListByContractId');
			unionLocalStore.removeAll();
			me.lookupReference('gridContractUnoinLocalCmb').clearValue();
		}
		if (isSchedule) {
			var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
			contractUnionScheduleStore.removeAll();
			me.lookupReference('gridContractUnoinScheduleCmb').clearValue();
		}
		if (isOccCode) {
			var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
			contractUnionScheduleOccStore.removeAll();
			me.lookupReference('gridContractUnoinScheduleOccCmb').clearValue();
		}
		if (isGridListReload) {
			var store = me.getStore('setupContractUnionScheduleOccupationScaleList');
			store.removeAll();
		}
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionScheduleOccupationScaleForm');
		me.currentGrid = me.lookupReference('contractUnionScheduleOccupationScaleGrid');
		var contractUnionScheduleOccCmb = me.lookupReference('gridContractUnoinScheduleOccCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractUnionScheduleOccupationId = contractUnionScheduleOccCmb.getValue();
		if (me.currentForm.isValid() && me.isValidContent()) {
			if(formFieldValues.presumedSalary !=null && formFieldValues.presumedSalary == 0.00){
				Helper.showMessage('Error', "Presumed Salary should be greater than 0.00", null, Ext.MessageBox.ERROR);	
				return false;			
		    }
			// update the record
			if (formFieldValues.contractUnionScheduleOccupationScaleId != null && formFieldValues.contractUnionScheduleOccupationScaleId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}

	},
	isValidContent : function() {
		if (this.lookupReference('gridContractUnoinScheduleOccCmb').getValue() == null) {
			Helper.showMessage('Error', 'You must select Occupation Code before saving.', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	enableButtonsOnRecordSelection : function(currentForm) {
		if (currentForm) {
			// Searching the delete button
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', currentForm)[0];
			if (deleteBtn) {
				// enabling delete button
				deleteBtn.setDisabled(true);
			}
		}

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
