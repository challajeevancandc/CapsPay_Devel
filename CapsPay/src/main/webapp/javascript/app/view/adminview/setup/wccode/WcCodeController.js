/**
 * Admin's setup - W/C Code detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wccode.WcCodeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wccode-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
