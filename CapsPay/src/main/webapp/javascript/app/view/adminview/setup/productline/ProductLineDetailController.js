/**
 * Admin's setup - product line detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.productline.ProductLineDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-productlinedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
	
});
