/**
 * Client - Client Contract detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractDetailController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientcontractdetail-viewctrl',
			onClearBtnClick : function() {
				this
						.resetFormFields(this
								.lookupReference('clientContractForm'));
				this.lookupReference('contractCmb').show();
				this.lookupReference('copyContractsFieldContainer').hide();
			},
			onToolBarCopyContractBtnClick : function(btn) {
				this.lookupReference('contractCmb').hide();
				this.lookupReference('copyContractsFieldContainer').show();
			},
			onCopyContractsBtnClick : function(btn) {
				// add code here to copy the contract to targeted client
			}
		});
