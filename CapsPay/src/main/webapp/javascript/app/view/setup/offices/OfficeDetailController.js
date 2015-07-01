/**
 * view controller of setup's office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.offices.OfficeDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.setupofficeviewctrl',
	onOfficeSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			debugger;
			//Getting the form Object
			var officeForm = this.lookupReference('officeform');
			officeForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(officeForm);
		}
	}
});
