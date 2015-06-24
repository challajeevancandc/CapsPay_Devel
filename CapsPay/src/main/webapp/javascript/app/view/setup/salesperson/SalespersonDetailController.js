/**
 * view controller of setup's salesperson detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.salesperson.SalespersonDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.setupsalespersonviewctrl',
	onSalespersonSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var salespersonForm = this.lookupReference('salespersonform');
			salespersonForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(salespersonForm);
		}
	}
});
