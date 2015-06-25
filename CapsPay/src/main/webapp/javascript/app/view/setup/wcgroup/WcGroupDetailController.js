/**
 * Admin's setup - W/C Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wcgroup.WcGroupDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupwcgroupdetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onWcGroupSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var wcGroupForm = this.lookupReference('setupwcgroupform');
			wcGroupForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(wcGroupForm);
		}
	}
});
