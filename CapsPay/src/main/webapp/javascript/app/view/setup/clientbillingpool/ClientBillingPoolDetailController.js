/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setupclientbillingpooldetailctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFn' ],
					onClientBillingPoolSelect : function(view, selectedRecord,
							item, index, event) {
						if (selectedRecord != undefined) {
							// Getting the form Object
							var clientBillingPoolForm = this
									.lookupReference('setupclientbillingpoolform');
							clientBillingPoolForm.loadRecord(selectedRecord);
							// calling this mixin function to enable the toolbar
							// buttons like save/delete/duplicate
							this
									.enableButtonsOnRecordSelection(clientBillingPoolForm);
						}
					}

				});
