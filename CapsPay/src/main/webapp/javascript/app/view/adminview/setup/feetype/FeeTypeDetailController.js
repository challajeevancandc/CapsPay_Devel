/**
 * Admin's setup - FeeType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-feetypedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onOverheadTypeViewRender : function() {
		debugger;
		var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		var store = this.getStore('overheadTypeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
});
