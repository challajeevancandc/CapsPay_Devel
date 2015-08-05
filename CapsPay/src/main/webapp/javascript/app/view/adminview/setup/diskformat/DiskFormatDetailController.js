/**
 * Admin's setup - disk format detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.diskformat.DiskFormatDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-diskformatdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
