/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setup-clientbillingpooldetail-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

				});
