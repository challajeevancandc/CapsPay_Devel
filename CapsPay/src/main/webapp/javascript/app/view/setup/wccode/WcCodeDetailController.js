/**
 * Admin's setup - W/C Code detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wccode.WcCodeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupwccodedetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onWcCodeDetailSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var wcCodeForm = this.lookupReference('setupwccodeform');
			wcCodeForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(wcCodeForm);
		}
	}
});
