/**
 * Admin's setup - cost group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.costgroup.CostGroupDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupcostgroupdetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onCostGroupSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var costGroupForm = this.lookupReference('setupcostgroupform');
			costGroupForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(costGroupForm);
		}
	}
});
