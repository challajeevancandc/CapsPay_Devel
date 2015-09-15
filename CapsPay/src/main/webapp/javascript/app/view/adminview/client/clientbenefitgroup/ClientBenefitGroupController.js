/**
 * Client - Client Benefit Group detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupController',
		{
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientbenefitgroup-viewctrl',
			populateClientBenefitGroupListBasedUponClient : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientBenefitGroupListStore = this.getStore('clientBenefitGroupList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientBenefitGroupListStore, clientCmb);
			}
		});
