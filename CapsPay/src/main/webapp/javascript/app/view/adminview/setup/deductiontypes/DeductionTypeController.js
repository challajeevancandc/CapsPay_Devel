/**
 * Admin's setup - DeductionType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-deductiontype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
