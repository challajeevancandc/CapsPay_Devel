/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-clientbillingpool-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
