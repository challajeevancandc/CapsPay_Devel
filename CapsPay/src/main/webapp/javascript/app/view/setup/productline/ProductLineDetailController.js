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
//	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
	
});
