/**
 * This is look up table view controller
 * put all handler or listeners login here
 * @author kshahu
 */
Ext.define('CapsPay.view.system.lookuptbl.LookUpTblDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	//mixins:['CapsPay.util.CommonToolbarFn'],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.lookuptblctrl',
	// initialization of view controller
	init : function(view) {
		//Getting the form reference
		this.currentForm = this.lookupReference('lookuptblform');
		//Getting the Grid reference
		this.currentGrid = this.lookupReference('lookuptblGrid');
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.currentForm);
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.id != null && formFieldValues.id != '') { //update the record
			this.saveFormDetails(this.currentGrid, this.currentForm,
					formFieldValues, true);
		} else { //new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm,
					formFieldValues, false);
		}

	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		this.deleteFormDetails(this.currentGrid, this.currentForm,
				this.currentForm.getValues());
	},

	//Duplicating the form data
	onDuplicateBtnClick : function(btn) {
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.id = "";
		this.addDuplicateRecord(this.currentGrid, this.currentForm,
				formFieldValues);
	},

	//Refreshing  the grid data
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.currentGrid, this.currentForm);
	},

	//On Grid Data selection
	onLookUpTblSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//load record in form
			this.currentForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	}
/*onLookUpTblSelect : function(view, selectedRecord, item, index, event) {
	if (selectedRecord != undefined) {
		//Getting the form Object
		var lookupTblForm = this.lookupReference('lookuptblform');
		lookupTblForm.loadRecord(selectedRecord);
		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
		this.enableButtonsOnRecordSelection(lookupTblForm);
	}
}*/
});
