Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBillingController',
{
	extend : 'Ext.app.ViewController',
	
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-invoice-adjustBilling-viewctrl',
	
	
	onEmployeeSelect : function(invoiceGroupId) {
		// Write code here to populate default values in view after view render
		var me = this;
		// populate office combo
		var invoiceGroupId = me.lookupReference('eorBillingInvoiceGroup').getValue();
		var eorEmployeeId = me.lookupReference('employeeNameCombo').getValue();
		var billingStore = me.getViewModel().getStore('billingList');
		billingStore.getProxy().setExtraParams ({
			'invoiceGroupId' : invoiceGroupId,
			'eorEmployeeId' : eorEmployeeId
		});
		billingStore.load();
	},
	
	getEmployeeList : function(invoiceGroupId) {
		// Write code here to populate default values in view after view render
		var me = this;
		var employeeListStore = me.getViewModel().getStore('employeeList');
		employeeListStore.getProxy().setExtraParams ({
			'invoiceGroupId' : invoiceGroupId
		});
		employeeListStore.load();
	},
	onSaveBtnClick : function() {/*
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		if(formFieldValues.calculatedOn == "F" || formFieldValues. isZeroNetCheck == 1) {
			formFieldValues.calculateBy = "F";
		}
		formFieldValues.description =  me.lookupReference('deductionTypeCombo').getRawValue();
		if (me.currentForm.isValid() && me.isRateValid()) {
			if (formFieldValues.timecardDeductionId != null && formFieldValues.timecardDeductionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			}	
			me.getDeductionList(me.timecardHeaderId);
		}
	*/}

});
