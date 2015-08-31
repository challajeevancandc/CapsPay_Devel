/**
 * Admin's setup - Futa Credit Reduction detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-futacreditreduction-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
