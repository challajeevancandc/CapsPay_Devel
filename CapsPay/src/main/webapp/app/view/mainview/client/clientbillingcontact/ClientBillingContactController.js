/**
 * Client - Client Billing Contact detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientbillingcontact.ClientBillingContactController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientbillingcontact-viewctrl'
		});
