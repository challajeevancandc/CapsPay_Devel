/**
 * Project - ProjectContract ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectcontract.ProjectContractController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.project-projectcontract-viewctrl',
			onClearBtnClick : function() {
				this
						.resetFormFields(this
								.lookupReference('projectContractForm'));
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
