/**
 * Admin's setup - FeeType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-feetype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('feeTypeGrid'), me.lookupReference('feeTypeForm'));
	},

	initViewModel : function(btn) {
		var me = this;
		if (!Permission.getIsMasterAdmin() && Permission.isUserAuthorized('CfFeeType_Credit_Debit_Acct', null) && !Permission.isUserAuthorized('CfFeeType_RO', null)) {
			me.lookupReference('feeType').setReadOnly(true);
			me.lookupReference('description').setReadOnly(true);
			me.lookupReference('contractCombo').setReadOnly(true);
			me.lookupReference('glAccountCmb').setReadOnly(true);
			me.lookupReference('rate').setReadOnly(true);
			me.lookupReference('unionLocalId').setReadOnly(true);
			me.lookupReference('rateType').setReadOnly(true);
			me.lookupReference('overheadTypeCmb').setReadOnly(true);
			me.lookupReference('costCodeOverheadTypeCmb').setReadOnly(true);
			me.lookupReference('uploadFilesOverheadTypeCmb').setReadOnly(true);
			me.lookupReference('status').setReadOnly(true);
			me.lookupReference('employeeType').setReadOnly(true);
			me.lookupReference('cbBasedOnWcomp').setReadOnly(true);
			me.lookupReference('isExcludeWorkersCompensationTypeCb').setReadOnly(true);
			me.lookupReference('workersCompensationType').disable();

			me.lookupReference('isCalculateOnTaxableGross').setReadOnly(true);
			me.lookupReference('isCalculateOnNonTaxableGross').setReadOnly(true);
			me.lookupReference('isCalculateOnTaxableExpenses').setReadOnly(true);
			me.lookupReference('isCalculateOnNonTaxableExpenses').setReadOnly(true);
			me.lookupReference('isCalculateOnWorkersCompensation').setReadOnly(true);
			me.lookupReference('isCalculateOnInvoiceTotal').setReadOnly(true);
			me.lookupReference('isCalculateOnTaxes').setReadOnly(true);			
			me.lookupReference('isCalculateOnFringes').setReadOnly(true);
			me.lookupReference('isAllowForBatch').setReadOnly(true);
			me.lookupReference('notBeforeClientPayrollWeeks').setReadOnly(true);
			me.lookupReference('notBeforeClientTotalGross').setReadOnly(true);
			me.lookupReference('notBeforePayDate').setReadOnly(true);
			me.lookupReference('minPersonInvoiceAmount').setReadOnly(true);
			me.lookupReference('capPersonInvoiceAmount').setReadOnly(true);
			me.lookupReference('minPersonDayInvoiceAmount').setReadOnly(true);
			me.lookupReference('capPersonDayInvoiceAmount').setReadOnly(true);
			me.lookupReference('minPersonPeriodInvoiceAmount').setReadOnly(true);
			me.lookupReference('capPersonPeriodInvoiceAmount').setReadOnly(true);
			me.lookupReference('capPersonYTDAmount').setReadOnly(true);
			me.lookupReference('minInvoiceAmount').setReadOnly(true);
			me.lookupReference('capTotalInvoiceAmount').setReadOnly(true);
		}
	},
	
	// For Overhead type combo store
	onOverheadTypeViewRender : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var overheadTypeStore = me.getStore('overheadTypeList');
		var costCodeOverheadTypeStore = me.getStore('costCodeOverheadTypeList');
		var uploadFilesOverheadTypeStore = me.getStore('uploadFilesOverheadTypeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(overheadTypeStore, eorCmb);
		Helper.getStoreRecordsBasedUponId(costCodeOverheadTypeStore, eorCmb);
		Helper.getStoreRecordsBasedUponId(uploadFilesOverheadTypeStore, eorCmb);
	},
	isBasedOnWorkersCompensationTypeChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('isExcludeWorkersCompensationTypeCb').show();
			me.lookupReference('feeTypeWCompForm').show();
		} else {
			me.lookupReference('feeTypeWCompForm').hide();
			me.lookupReference('workersCompensationType').clearValue();
			me.lookupReference('isExcludeWorkersCompensationTypeCb').hide();
			me.lookupReference('isExcludeWorkersCompensationTypeCb').setValue(false);
		}
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var me = this;
			// store feeTypeId
			me.feeTypeId = selectedRecord.get('feeTypeId');
			// Getting the current form object
			me.currentForm = me.lookupReference('feeTypeForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			
			// Load effective dated rows combo store
			var feeWorkersCompensationListStore = me.getStore('feeWorkersCompensationList');
			feeWorkersCompensationListStore.getProxy().setExtraParams({
				feeTypeId : selectedRecord.get('feeTypeId')
			});
		try{
		if (selectedRecord && selectedRecord.data.rateType === 'Per Paycheck') {
			me.lookupReference('isCalculateOnTaxableGross').setValue(false);
			me.lookupReference('isCalculateOnTaxableGross').setDisabled(true);

			me.lookupReference('isCalculateOnNonTaxableGross').setValue(false);
			me.lookupReference('isCalculateOnNonTaxableGross').setDisabled(true);

			me.lookupReference('isCalculateOnTaxableExpenses').setValue(false);
			me.lookupReference('isCalculateOnTaxableExpenses').setDisabled(true);

			me.lookupReference('isCalculateOnNonTaxableExpenses').setValue(false);
			me.lookupReference('isCalculateOnNonTaxableExpenses').setDisabled(true);
		} else {
			me.lookupReference('isCalculateOnTaxableGross').setDisabled(false);
			me.lookupReference('isCalculateOnNonTaxableGross').setDisabled(false);
			me.lookupReference('isCalculateOnTaxableExpenses').setDisabled(false);
			me.lookupReference('isCalculateOnNonTaxableExpenses').setDisabled(false);
		}
		}catch(err){
			 console.error('An error occurred in onRateTypeChange:', error);
		}
			feeWorkersCompensationListStore.load(function(records, operation, success) {
				if (success) {
					Ext.MessageBox.hide();
					if (records.length > 0) {
						if (feeWorkersCompensationListStore) {
							var json = [];
							var selectedWComp = "";
							for (var i = 0; i < feeWorkersCompensationListStore.getCount(); i++ ) {
								if (feeWorkersCompensationListStore.getAt(i).data.workersCompensationType) {
									if (selectedWComp.length > 0)
										selectedWComp += '","';
									selectedWComp += feeWorkersCompensationListStore.getAt(i).data.workersCompensationType;
									json[i] = feeWorkersCompensationListStore.getAt(i).data.workersCompensationType;
								}
							}
							var itemSelectorField = me.lookupReference('workersCompensationType');
							itemSelectorField.setValue(json);
						}
					}
				}
			});
		}
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('feeTypeForm');
		me.currentGrid = me.lookupReference('feeTypeGrid');
		var feeTypesForm = me.lookupReference('feeTypesForm').getValues();
		
		feeTypesForm.feeTypeId = feeTypesForm.feeTypeId[0];
		feeTypesForm.updateCount = feeTypesForm.updateCount[0];
		delete feeTypesForm.feeWorkersCompensationId;
		
		if (me.lookupReference('glAccountCmb').getSelectedRecord()) {
			feeTypesForm.glAccount = me.lookupReference('glAccountCmb').getSelectedRecord().get('glAccount');
		}
		if (me.lookupReference('overheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.overheadType = me.lookupReference('overheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		if (me.lookupReference('costCodeOverheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.costCodeOverheadType = me.lookupReference('costCodeOverheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		if (me.lookupReference('uploadFilesOverheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.uploadFilesOverheadType = me.lookupReference('uploadFilesOverheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		var feeWorkersCompensationDtoList = [];
		var itemSelectorFieldList = me.lookupReference('workersCompensationType').getValue();
		for (var i = 0; i < itemSelectorFieldList.length; i++ ) {
			feeTypeWCompForm = me.lookupReference('feeTypeWCompForm').getValues();
			feeTypeWCompForm.feeTypeId = me.lookupReference('feeTypeId').getValue();
			feeTypeWCompForm.workersCompensationType = itemSelectorFieldList[i];
			feeWorkersCompensationDtoList.push(feeTypeWCompForm);
		}
		feeTypesForm.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;

		var formFieldValues = feeTypesForm;
		if (me.currentForm.isValid() && me.isFeeTypeValid()) {
			// update the record
			if (formFieldValues.feeTypeId != null && formFieldValues.feeTypeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	isFeeTypeValid : function() {
		var me = this;
		if (me.lookupReference('cbBasedOnWcomp').getValue() && me.lookupReference('workersCompensationType').getValue().length <= 0) {
			Helper.showMessage('Error', 'You must select at least one WComp Type', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	onRateTypeChange: function(view, selectedRecord, item, index, event) {
		var me = this;
		try{
		if (selectedRecord && selectedRecord.data.id === 'Per Paycheck') {
			me.lookupReference('isCalculateOnTaxableGross').setValue(false);
			me.lookupReference('isCalculateOnTaxableGross').setDisabled(true);

			me.lookupReference('isCalculateOnNonTaxableGross').setValue(false);
			me.lookupReference('isCalculateOnNonTaxableGross').setDisabled(true);

			me.lookupReference('isCalculateOnTaxableExpenses').setValue(false);
			me.lookupReference('isCalculateOnTaxableExpenses').setDisabled(true);

			me.lookupReference('isCalculateOnNonTaxableExpenses').setValue(false);
			me.lookupReference('isCalculateOnNonTaxableExpenses').setDisabled(true);
		} else {
			me.lookupReference('isCalculateOnTaxableGross').setDisabled(false);
			me.lookupReference('isCalculateOnNonTaxableGross').setDisabled(false);
			me.lookupReference('isCalculateOnTaxableExpenses').setDisabled(false);
			me.lookupReference('isCalculateOnNonTaxableExpenses').setDisabled(false);
		}
		}catch(err){
			 console.error('An error occurred in onRateTypeChange:', error);
		}

	}
});