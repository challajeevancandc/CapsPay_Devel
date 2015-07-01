/**
 * Admin's setup - DeductionType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.deductiontypes.DeductionTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupdeductiontypedetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
