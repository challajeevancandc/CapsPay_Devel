/**
 * view controller of setup's union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unions.UnionDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
//	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setupunionviewctrl'
//	onUnionSelect : function(view, selectedRecord, item, index, event) {
//		if (selectedRecord != undefined) {
//			// Getting the form Object
//			var unionForm = this.lookupReference('unionform');
//			unionForm.loadRecord(selectedRecord);
//			// calling this mixin function to enable the toolbar buttons like
//			// save/delete/duplicate
//			this.enableButtonsOnRecordSelection(unionForm);
//		}
//	}
});
