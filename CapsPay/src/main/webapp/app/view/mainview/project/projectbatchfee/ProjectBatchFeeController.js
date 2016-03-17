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
						Helper.setTrackingKeys(me);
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
					}
				});
