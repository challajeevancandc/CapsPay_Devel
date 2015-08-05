/**
 * Admin's setup - W/C Code detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wccode.WcCodeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wccodedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
