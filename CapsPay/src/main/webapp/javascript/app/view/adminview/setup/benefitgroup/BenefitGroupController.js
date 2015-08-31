/**
 * Admin's setup - Benefit Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroupController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-benefitgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click in current view
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
