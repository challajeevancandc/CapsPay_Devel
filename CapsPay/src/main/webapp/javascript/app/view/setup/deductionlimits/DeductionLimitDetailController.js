/**
 * Admin's setup - Deduction Limit detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.deductionlimits.DeductionLimitDetailController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setupdeductionlimitdetailctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
		});
