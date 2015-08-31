/**
 * view controller of setup's union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.UnionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-union-viewctrl'
});
