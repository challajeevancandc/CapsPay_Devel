/**
 * Admin's setup - Deduction Limit detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimitController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setup-deductionlimit-viewctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
		});
