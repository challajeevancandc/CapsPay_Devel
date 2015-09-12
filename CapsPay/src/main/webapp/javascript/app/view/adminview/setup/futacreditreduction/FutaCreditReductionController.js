/**
 * Admin's setup - Futa Credit Reduction detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-futacreditreduction-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	//Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('futaCreditReductionForm');
		this.currentGrid = this.lookupReference('futaCreditReductionGrid');
		var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.futaCreditReductionId != null && formFieldValues.futaCreditReductionId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	}
});
