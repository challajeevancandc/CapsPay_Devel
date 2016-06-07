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
			
			populateProjectContractListBasedUponProject : function() {
				var me = this;
				var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
				var projectContractListStore = me.getStore('projectContractList');
				
				if (projectCmb.getValue()) {
					// To populate Union Local Combo based on contractID
					projectContractListStore.getProxy().setExtraParams({
						'projectId' : projectCmb.getValue()
					});
					projectContractListStore.load();
				}
				// load copy to Project combo list
				this.fetchProjectList(Helper.getClientId(), '');
			},
			
			onStoreDataChange : function(store,eOpts) {
				var me = this;
				var copyContractBtn = Ext.ComponentQuery.query('button[text="Copy Contracts"]', me.getView())[0];
				if (store.getCount() > 0) {
					if (copyContractBtn) {
						copyContractBtn.setDisabled(false);
					}
				} else {
					if (copyContractBtn) {
						copyContractBtn.setDisabled(true);
					}
				}
			},
			
			initViewModel : function(viewModel) {
				var copyContractBtn = Ext.ComponentQuery.query('button[text="Copy Contracts"]', this.getView())[0];
				if (copyContractBtn != undefined) {
					copyContractBtn.setDisabled(false);
				}
			},
			
			onKeyEnter :  function(projectCombo, e) {
		        if (e.getKey() == e.ENTER) {
		        	this.fetchprojectList(Helper.getClientId(), Helper.getProjectId());
		        }
		    },
		    
		    fetchProjectList : function(clientId, projectId) {
		    	var clientHeaderCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var copyToProjectListStore = this.getStore('projectComboList');
				copyToProjectListStore.getProxy().setExtraParams({
					'clientId' : clientHeaderCombo.getValue(),
					'projectId' : projectId
				});
				copyToProjectListStore.load();
			},
			
			onContractSelect : function(field, newValue, oldValue) {
				if (field.getSelectedRecord()) {
					this.lookupReference('txtContractType').setValue(field.getSelectedRecord().get('contractType'));
				}
			},
			
			//overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('projectContractForm');
				this.currentGrid = this.lookupReference('projectContractGrid');
				var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
				var cmbContract = this.lookupReference('contractCmb').getRawValue();
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.projectId = projectCmb.getValue();
				formFieldValues.contractName = cmbContract;
				//Mixin - function to save the form
				if (formFieldValues.projectContractId != null && formFieldValues.projectContractId != '') { // update the record
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			},
		    
			onClearBtnClick : function() {
				var me = this;
				me.resetFormFields(me.lookupReference('projectContractForm'));
				me.lookupReference('contractCmb').show();
				me.lookupReference('copyContractsFieldContainer').hide();
			},
			onRefreshBtnClick : function(btn) {
				var me = this;
				me.lookupReference('contractCmb').getStore().load();
				me.lookupReference('contractCmb').show();
				me.lookupReference('copyContractsFieldContainer').hide();
				me.reloadGrid(this.lookupReference('projectContractGrid'), this.lookupReference('projectContractForm'));
			},
			onToolBarCopyContractBtnClick : function(btn) {
				var me = this;
				me.lookupReference('contractCmb').hide();
				me.lookupReference('copyContractsFieldContainer').show();
			},
			
			onCopyContractsBtnClick : function(btn) {
				var me = this;
				// add code here to copy the contract to targeted project
				var projectHeaderCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
				var projectCmb = me.lookupReference('projectCombo');
				if (!projectCmb.isValid() || projectCmb.getValue() == '') {
					Helper.showMessage('Error', 'You must select a Project to copy to', btn, Ext.MessageBox.ERROR);
					return ;
				}
				
				if (projectCmb.isValid() && projectCmb.getValue() == projectHeaderCmb.getValue()) {
					Helper.showMessage('Error', 'You must select a different Project to copy to', btn, Ext.MessageBox.ERROR);
					return ;
				}
				var copyToProjectId = projectCmb.getValue();
				if (copyToProjectId != null && projectHeaderCmb.getValue() != null) {
					var formFieldValues = me.lookupReference('projectContractForm').getValues();
					formFieldValues.copyToProjectId = copyToProjectId;
					formFieldValues.projectId = projectHeaderCmb.getValue();
					formFieldValues.projectContractId = null;
					formFieldValues.copyTargetOverwrite = false ;
//					formFieldValues.copyTargetHasContracts = false;
					formFieldValues.updateUser = Helper.getLoginUserId();
					Helper.showProgressWin('Copying...','Please wait...');
					me.submitAjaxRequest(formFieldValues);
					me.resetFormFields(me.lookupReference('projectContractForm'));
					me.lookupReference('contractCmb').show();
					me.lookupReference('copyContractsFieldContainer').hide();
				}
			},
			
			submitAjaxRequest : function(formValues) {
				var me = this;
				Ext.Ajax.setTimeout(360000);
				Ext.Ajax.request({
					url : 'projectContractController/saveOrUpdateProjectContract',
					timeout: 360000, //120 seconds
					method : 'POST',
					jsonData : formValues,
					success : function(response) {
						try {
							Ext.MessageBox.hide();
							var record = Ext.decode(response.responseText);
							if (record != undefined) {
								if (record.copyTargetHasContracts == true) {
									Ext.Msg.show({
									    title:'Overwrite Project contracts?',
									    message: 'The target Project already has contracts. If you click YES, they will be deleted and these will be copied.',
									    buttons: Ext.Msg.YESNO,
									    icon: Ext.Msg.QUESTION,
									    fn: function(btn) {
									        if (btn === 'yes') {
									        	Helper.showProgressWin('Copying...','Please wait...');
									        	record.copyTargetOverwrite = true;
									        	me.submitAjaxRequest(record);
									        }
									    }
									});
								}
								 if (record.copyTargetHasContracts == false) {
									 Helper.showMessage('Information', 'The contracts were copied to the selected project.', null, Ext.MessageBox.INFO);
								 }
							}
						} catch (ex) {
							Ext.MessageBox.hide();
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
						}
					},
					failure : function(response) {
						Ext.MessageBox.hide();
						if (response.responseText) {
							Ext.Msg.alert('Error', response.responseText);
						} else {
							Ext.Msg.alert('Whoops', 'Something wrong happened!');
						}
					}
				});
			}
		});
