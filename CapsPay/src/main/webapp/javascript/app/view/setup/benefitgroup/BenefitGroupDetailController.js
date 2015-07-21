/**
 * Admin's setup - Benefit Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.benefitgroup.BenefitGroupDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setup-benefitgroupdetail-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click in current view
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
				
				});
