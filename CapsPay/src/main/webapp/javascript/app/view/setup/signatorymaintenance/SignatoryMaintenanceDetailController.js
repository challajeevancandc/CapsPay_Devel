/**
 * view controller of setup's SignatoryMaintenance detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.setupsignatorymaintenanceviewctrl',
	onSignatoryMaintenanceSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var signatorymaintenanceForm = this.lookupReference('signatorymaintenanceform');
			signatorymaintenanceForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(signatorymaintenanceForm);
		}
	}
});
