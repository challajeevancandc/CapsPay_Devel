/**
 * Client - Client Prod Job Number detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientprodjobnumberdetail-viewctrl'
				});
