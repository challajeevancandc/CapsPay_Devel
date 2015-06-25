/**
 * Admin's setup - disk format detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.diskformat.DiskFormatDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupdiskformatdetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onDiskFormatSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var diskFormatForm = this.lookupReference('setupdiskformatform');
			diskFormatForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(diskFormatForm);
		}
	}
});
