/**
 *Eor - Eor maintenance detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-maintenance-viewctrl',
	//Overiding the mixin function to provide diferent functionality
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('eorMaintenanceForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var eorStatusList = this.getStore('eorStatusList');
			eorStatusList.getProxy().setExtraParams({
				eorId : selectedRecord.get('eorId')
			});
			eorStatusList.load();		
		}
	},
	//Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('eorMaintenanceForm');
		this.currentGrid = this.lookupReference('eorMaintenanceGrid');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
			// update the record
			if (formFieldValues.eorId != null && formFieldValues.eorId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(btn) {
		this.getStore('eorStatusList').removeAll();
		this.resetFormFields(this.lookupReference('eorMaintenanceForm'));
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.getStore('eorStatusList').removeAll();
		this.reloadGrid(this.lookupReference('eorMaintenanceGrid'), this.lookupReference('eorMaintenanceForm'));
	}
	
});
