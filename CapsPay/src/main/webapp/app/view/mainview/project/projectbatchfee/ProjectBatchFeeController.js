/**
 * Project - ProjectBatchFee detail ViewController.
 * 
 * @author svangara
 */

Ext.define(
				'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.project-projectbatchfee-viewctrl',
					// On Grid Data selection populate detail form
					onGridRecordSelect : function(view, selectedRecord, item, index, event) {
						var me = this;
						if (selectedRecord != undefined) {
							// Getting the current form object
							me.currentForm = me.lookupReference(me.getView().formReference);
							// load record in form
							me.currentForm.loadRecord(selectedRecord);
							// calling me mixin function to enable the toolbar
							// buttons like save/delete/duplicate
							me.enableButtonsOnRecordSelection(me.currentForm);
						}
					},
					populateProjectFeeListBasedOnProjectId : function() {
						var me = this;
						var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
						var projectFeeListStore = me.getStore('projectBatchFeeList');
						if (projectCmb.getValue()) {
							projectFeeListStore.getProxy().setExtraParams({
								'projectId' : projectCmb.getValue()
							});
							projectFeeListStore.load();
						}
						me.setTrackingKeys();
					},
					onSaveBtnClick : function(btn) {
						var me = this;
						me.currentForm = me.lookupReference('projectBatchFeeForm');
						me.currentGrid = me.lookupReference('projectBatchFeeGrid');
						var projectHeaderCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
						var formFieldValues = me.currentForm.getValues();
						formFieldValues.projectId = projectHeaderCmb.getValue();

						if (me.lookupReference('feeTypeCombo').getSelectedRecord()) {
							formFieldValues.feeType = me.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
						}
						if (me.currentForm.isValid() && me.isProjectBatchFeeValid()) {
							// update the record
							if (formFieldValues.projectBatchFeeId != null && formFieldValues.projectBatchFeeId != '') {
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
							} else { // new record saving
								me.saveFormDetails(me.currentGrid,me.currentForm, formFieldValues, false);
							}
						}
					},
					isProjectBatchFeeValid : function() {
						var me = this;
						if (me.lookupReference('txtRate').getValue() == null) {
							Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
							return false;
						}
						return true;
					},
					
					setTrackingKeys : function() {
						var me = this;
						var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
						if(trackingKeyRecord != undefined ) {
							if (trackingKeyRecord.setName.toUpperCase() != 'NONE') {
								if(trackingKeyRecord.tk1Allow == 1) {
									if(trackingKeyRecord.tk1Req != null && trackingKeyRecord.tk1Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk1Name)) {
										me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
									} else {
										me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
									}
									me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
									me.lookupReference('tk1Name').show();
									me.lookupReference('tk1Column').show();
								} else {
									me.lookupReference('tk1Name').hide();
									me.lookupReference('tk1Column').hide();
								}
								if(trackingKeyRecord.tk2Allow == 1) {
									if(trackingKeyRecord.tk2Req != null && trackingKeyRecord.tk2Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk2Name)) {
										me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
									} else {
										me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
									}
									me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
									me.lookupReference('tk2Name').show();
									me.lookupReference('tk2Column').show();
								} else {
									me.lookupReference('tk2Name').hide();
									me.lookupReference('tk2Column').hide();
								}
								if(trackingKeyRecord.tk3Allow == 1) {
									if(trackingKeyRecord.tk3Req != null && trackingKeyRecord.tk3Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk3Name)) {
										me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
									} else {
										me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
									}
									me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
									me.lookupReference('tk3Name').show(); 
									me.lookupReference('tk3Column').show();
								} else {
									me.lookupReference('tk3Name').hide();
									me.lookupReference('tk3Column').hide();
								}
								if(trackingKeyRecord.tk4Allow == 1) {
									if(trackingKeyRecord.tk4Req != null && trackingKeyRecord.tk4Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk4Name)) {
										me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
									} else {
										me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
									}
									me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
									me.lookupReference('tk4Name').show();
									me.lookupReference('tk4Column').show();
								} else {
									me.lookupReference('tk4Name').hide();
									me.lookupReference('tk4Column').hide();
								}
								if(trackingKeyRecord.tk5Allow == 1) {
									if(trackingKeyRecord.tk5Req != null && trackingKeyRecord.tk5Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk5Name)) {
										me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
									} else {
										me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
									}
									me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
									me.lookupReference('tk5Name').show();
									me.lookupReference('tk5Column').show();
								} else {
									me.lookupReference('tk5Name').hide();
									me.lookupReference('tk5Column').hide();
								}
								if(trackingKeyRecord.tk6Allow == 1) {
									if(trackingKeyRecord.tk6Req != null && trackingKeyRecord.tk6Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk6Name)) {
										me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
									} else {
										me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
									}
									me.lookupReference('tk6Column').setText(trackingKeyRecord.tk6Name);
									me.lookupReference('tk6Name').show();
									me.lookupReference('tk6Column').show();
								} else {
									me.lookupReference('tk6Name').hide();
									me.lookupReference('tk6Column').hide();
								}
								if(trackingKeyRecord.tk7Allow == 1) {
									if(trackingKeyRecord.tk7Req != null && trackingKeyRecord.tk7Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk7Name)) {
										me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
									} else {
										me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
									}
									me.lookupReference('tk7Column').setText(trackingKeyRecord.tk7Name);
									me.lookupReference('tk7Name').show();
									me.lookupReference('tk7Column').show();
								} else {
									me.lookupReference('tk7Name').hide();
									me.lookupReference('tk7Column').hide();
								}
								if(trackingKeyRecord.tk8Allow == 1) {
									if(trackingKeyRecord.tk8Req != null && trackingKeyRecord.tk8Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk8Name)) {
										me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
									} else {
										me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
									}
									me.lookupReference('tk8Column').setText(trackingKeyRecord.tk8Name);
									me.lookupReference('tk8Name').show();
									me.lookupReference('tk8Column').show();
								} else {
									me.lookupReference('tk8Name').hide();
									me.lookupReference('tk8Column').hide();
								}
								if(trackingKeyRecord.tk9Allow == 1) {
									if(trackingKeyRecord.tk9Req != null && trackingKeyRecord.tk9Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk9Name)) {
										me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
									} else {
										me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
									}
									me.lookupReference('tk9Column').setText(trackingKeyRecord.tk9Name);
									me.lookupReference('tk9Name').show();
									me.lookupReference('tk9Column').show();
								} else {
									me.lookupReference('tk9Name').hide();
									me.lookupReference('tk9Column').hide();
								}
								if(trackingKeyRecord.tk10Allow == 1) {
									if(trackingKeyRecord.tk10Req != null && trackingKeyRecord.tk10Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk10Name)) {
										me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
									} else {
										me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
									}
									me.lookupReference('tk10Column').setText(trackingKeyRecord.tk10Name);
									me.lookupReference('tk10Name').show();
									me.lookupReference('tk10Column').show();
								} else {
									me.lookupReference('tk10Name').hide();
									me.lookupReference('tk10Column').hide();
								}
							} else {
								if(me.lookupReference('trackingKeysFieldSet')){
									me.lookupReference('trackingKeysFieldSet').hide();
								}
							}
							
						}
					
					}
				});
