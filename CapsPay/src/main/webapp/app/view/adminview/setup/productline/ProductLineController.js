/**
 * Admin's setup - product line detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.productline.ProductLineController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-productline-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
	
});
