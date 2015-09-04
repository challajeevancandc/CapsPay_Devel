/**
 *Eor - Eor maintenance detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-maintenancedetail-viewctrl',
	//Overiding the mixin function to provide diferent functionality
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this
					.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//add code here to populate w2 period information
		}
	},
	
	 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
			if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, false);
			}
		}
	}
});
