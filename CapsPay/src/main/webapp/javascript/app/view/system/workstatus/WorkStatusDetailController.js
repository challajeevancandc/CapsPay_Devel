/**
 * view controller of system's W/c Mapping view
 * @author svangara
 */

Ext.define('CapsPay.view.system.workstatus.WorkStatusDetailController', {
	extend : 'Ext.app.ViewController',
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.workstatusviewctrl',
	onWorkStatusSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var workStatusForm = this.lookupReference('workstatusform');
			workStatusForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(workStatusForm);
		}
	}
});
