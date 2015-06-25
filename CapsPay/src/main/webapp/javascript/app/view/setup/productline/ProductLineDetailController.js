/**
 * Admin's setup - product line detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.productline.ProductLineDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupproductlinedetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onHolidayDateSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var productLineForm = this.lookupReference('setupproductlineform');
			productLineForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(productLineForm);
		}
	}
});
