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
//	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
