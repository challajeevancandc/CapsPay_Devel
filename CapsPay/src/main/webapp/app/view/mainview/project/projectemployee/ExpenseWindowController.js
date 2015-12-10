/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ExpenseWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-expensewindow-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	parentViewController : null,
	
    onCalculateAmount : function() {
    	var txtQuantity = this.lookupReference('txtQuantity').getValue();
    	var txtRate = this.lookupReference('txtRate').getValue();
    	var total = txtQuantity * txtRate;
    	this.lookupReference('txtAmount').setValue(total);
    },
    
    onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('expenseWindowForm');
		me.currentGrid = me.lookupReference('expenseWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		var expenseDefinitionCmb = me.lookupReference('expenseDefinitionCmb').getRawValue();
		formFieldValues.expenseName = expenseDefinitionCmb; 
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.projectEmployeeExpenseId != null && formFieldValues.projectEmployeeExpenseId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid,me.currentForm, formFieldValues, false);
			}
		}
	}

});
