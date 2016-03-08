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
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('expenseWindowForm');
		var currentGrid = me.lookupReference('expenseWindowGrid');
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		//disbale refresh button
		if(refreshBtn != undefined) {
			refreshBtn.disable();
		}
		//resetting the form on refresh button click
		currentForm.reset();
		//Disabling the buttons like delete and duplicate when list reload
		this.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if(currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			currentGrid.clearFilters(true);
			//enable refresh button
			if(refreshBtn != undefined) {
				refreshBtn.enable();
			}
			//Hide the progress bar upon success of operation
			//Ext.MessageBox.hide();
		} else {
//			currentGrid.clearFilters(true);
			//reload the store of grid
			currentGrid.getStore().load(function() {
				//Hide the progress bar upon success of operation
				//Ext.MessageBox.hide();
				//enable refresh button
				if(refreshBtn != undefined) {
					refreshBtn.enable();
				}
			});
		}
	}

});
