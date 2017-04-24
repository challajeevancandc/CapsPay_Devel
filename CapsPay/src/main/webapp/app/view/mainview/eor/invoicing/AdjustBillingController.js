Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBillingController', {
	extend : 'Ext.app.ViewController',

	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-invoice-adjustBilling-viewctrl',
	requires : ['CapsPay.view.mainview.eor.invoicing.CPJNSearchWindow'],
	clientId : null,

	onEmployeeSelect : function() {
		var me = this;
		me.getBillingList();
	},

	onBillingTypeSelect : function() {
		var me = this;
		me.getBillingList();
	},

	getBillingList : function() {
		var me = this;
		// populate office combo
		var invoiceGroupId = me.lookupReference('eorBillingInvoiceGroup').getValue();
		var eorEmployeeId = me.lookupReference('employeeNameCombo').getValue();
		var billingTypeId = me.lookupReference('billingTypeCombo').getValue();
		var billingType = null;
		if (me.lookupReference('billingTypeCombo').getSelectedRecord()) {
			var billingType = me.lookupReference('billingTypeCombo').getSelectedRecord().get('billingType');
		}

		var billingStore = me.getViewModel().getStore('billingList');
		billingStore.getProxy().setExtraParams({
			'invoiceGroupId' : invoiceGroupId,
			'eorEmployeeId' : eorEmployeeId,
			'billingTypeId' : billingTypeId,
			'billingType' : billingType
		});
		billingStore.load();
		me.loadAdujustBillingNoteList();
	},

	getEmployeeList : function(invoiceGroupId) {
		// Write code here to populate default values in view after view render
		var me = this;
		var employeeListStore = me.getViewModel().getStore('employeeList');
		employeeListStore.getProxy().setExtraParams({
			'invoiceGroupId' : invoiceGroupId
		});
		employeeListStore.load();
	},

	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('adjustBillingForm1'));
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference('adjustBillingListGrid'), this.lookupReference('adjustBillingForm1'));
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('adjustBillingForm');
			// load record in form
			me.lookupReference('adjustBillingForm1').loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.lookupReference('adjustBillingCPJN').enable();
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	loadAdujustBillingNoteList : function() {
		var me = this;
		var eorEmployeeDataNoteStore = me.getStore('adjustBillingNoteList');
		eorEmployeeDataNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('employeeNameCombo').getValue(),
			'parentTable' : 'BLADJ'
		});
		eorEmployeeDataNoteStore.load();
	},

	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('adjustBillingForm');
		me.currentGrid = me.lookupReference('adjustBillingListGrid');
		var formFieldValues = me.lookupReference('adjustBillingForm1').getValues();
		formFieldValues.lineType = me.lookupReference('lineTypeField').getValue();
		formFieldValues.taxableAmount = me.lookupReference('taxableAmountField').getValue();
		formFieldValues.amountBilledOn = me.lookupReference('billedOnField').getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.timecardBillingId != null && formFieldValues.timecardBillingId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, true);
			} else {
				Helper.showMessage('Error', 'Please Select the record first.', null, Ext.MessageBox.ERROR);
			}
		}
	},

	onAddUpdateAdujustBillingNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adjustBillingNoteForm');
		me.currentGrid = me.lookupReference('adjustBillingNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('employeeNameCombo').getValue();
		formFieldValues.parentTable = 'BLADJ';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteAdjustBillingNote').setDisabled(true);
		}
	},

	onClearAdjustBillingNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('adjustBillingNoteForm').reset();
		me.lookupReference('deleteAdjustBillingNote').setDisabled(true);
	},

	onDeleteAdjustBillingNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adjustBillingNoteForm');
		me.currentGrid = me.lookupReference('adjustBillingNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	adjustBillingNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('adjustBillingNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			me.lookupReference('deleteAdjustBillingNote').setDisabled(false);
		}
	},

	onTaxRateChange : function(field, newVal, oldVal, e) {
		var newTaxRate = field.getValue(), form = field.up('form').getForm();

		if (form) {
			if (e && e.event) e.event.stopEvent();
			var taxableAmountBilledOnField = form.findField('amountBilledOn'), amountField = form.findField('amount'), calculateBy = form.findField("calculateBy");
			var newAmount = 0, taxableAmountBilledOn = taxableAmountBilledOnField.getValue();
			amountField.suspendEvents();
			switch (calculateBy.getValue()) {
				case '%':
					newAmount = (taxableAmountBilledOn * newTaxRate) / 100;
					amountField.setValue(newAmount);
					break;
				case 'FLATC':
					amountField.setValue(newTaxRate);
					break;
				case 'FLATH':
					amountField.setValue(newTaxRate);
					break;
			}
			amountField.resumeEvents();
		}
	},

	onAmountValChange : function(field, newVal, oldVal, e) {
		var newAmount = field.getValue(), form = field.up('form').getForm();

		if (form) {
			if (e && e.event) e.event.stopEvent();
			var taxableAmountBilledOnField = form.findField('amountBilledOn'), taxRateField = form.findField('taxRate'), calculateBy = form.findField("calculateBy");
			var newTaxRate = 0, taxableAmountBilledOn = taxableAmountBilledOnField.getValue();
			taxRateField.suspendEvents();
			switch (calculateBy.getValue()) {
				case '%':
					newTaxRate = (100 * newAmount) / taxableAmountBilledOn;
					taxRateField.setValue(newTaxRate);
					break;
				case 'FLATC':
					taxRateField.setValue(newAmount);
					break;
				case 'FLATH':
					taxRateField.setValue(newAmount);
					break;
			}
			taxRateField.resumeEvents();
		}
	},

	onCalculationChange : function(field, e) {
		var calculateBy = field.getValue(), form = field.up('form').getForm();

		if (form) {
			if (e && e.event) e.event.stopEvent();
			var taxableAmountBilledOnField = form.findField('amountBilledOn'), taxRateField = form.findField('taxRate'), amountField = form.findField('amount');

			var newAmount = amountField.getValue(), newTaxRate = taxRateField.getValue(), taxableAmountBilledOn = taxableAmountBilledOnField.getValue();
			amountField.suspendEvents();
			switch (calculateBy) {
				case '%':
					newAmount = (taxableAmountBilledOn * newTaxRate) / 100;
					amountField.setValue(newAmount);
					break;
				case 'FLATC':
					amountField.setValue(newTaxRate);
					break;
				case 'FLATH':
					amountField.setValue(newTaxRate);
					break;
			}
			amountField.resumeEvents();
		}
	},
	
	onclientProductionJobNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('txtClientProductionJobNumberId').setValue('');
			me.lookupReference('txtclientProductionJobNumber').setValue('');
		}
	},
	
	onFindCPJNBtnClick : function(btn) {
		// To Open the CPJN search window and populate CPJN list
		var me = this;
		me.fetchCPJNList();
	},

	onclientProductionJobNumberEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchCPJNList();
		}
	},
	
	fetchCPJNList : function() {
		// To Open the vendor search window
		var me = this;
		var cpjnSearchWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.CPJNSearchWindow');
		var cpjnSearchViewController = cpjnSearchWindow.getController();
		if (me.lookupReference('txtclientProductionJobNumber').getValue().trim() != '') {
			cpjnSearchViewController.lookupReference('txtclientProductionJobNumber').setValue(me.lookupReference('txtclientProductionJobNumber').getValue());
			cpjnSearchViewController.clientId = me.clientId;
			var cpjnSearchStore = cpjnSearchViewController.getStore('cpjnSearchList');
			cpjnSearchStore.getProxy().setExtraParams({
				'clientId' : me.clientId,
				'productionJobNumber' : me.lookupReference('txtclientProductionJobNumber').getValue().trim()
			});
			cpjnSearchStore.load(function(records, operation, success) {
				if (success) {
					if (cpjnSearchStore.getCount() == 0) {
						Helper.showMessage('CPJN Search Results', 'This CPJN cannot be found.', null, Ext.MessageBox.ERROR);
					} else if (cpjnSearchStore.getCount() == 1) {
						var selectedRecord = cpjnSearchStore.getAt(0);
						me.lookupReference('txtclientProductionJobNumber').setValue(selectedRecord.get('productionJobNumber') + ' - ' + selectedRecord.get('productionJobNumberDescription'));
						me.lookupReference('txtClientProductionJobNumberId').setValue(selectedRecord.get('clientProductionJobNumberId'));
						// close the window
						cpjnSearchWindow.destroy();
					}
				}
			});
		}
		// pass parent controller to pop up window
		cpjnSearchViewController.parentViewController = me;
	}
});
