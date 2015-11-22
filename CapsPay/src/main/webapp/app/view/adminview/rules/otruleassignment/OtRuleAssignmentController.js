Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otruleassignment-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	onContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
//		this.loadOTRuleList(false);
		me.resetFormFields(me.lookupReference('otRuleAssignmentForm'));
		this.loadOTRuleList(true);
		},
		loadOTRuleList : function(isGridListReload) {
			var me = this;
			me.clearComboStore(true, true, true, true);
			var contractNameCmb = this.lookupReference('contractComboForOtRuleAssignment');
			var unionLocalStore = this.getStore('contractUnionComboListByContractId');
			var oTRulestore = this.getStore('otRuleAssignmentList');
	//		var oTRulestore = this.getStore('nightPremiumAssignmentList');
	
			if (contractNameCmb.getValue()) {
				// To populate Union Local Combo based on contractID
				unionLocalStore.getProxy().setExtraParams ({
					'contractId' : contractNameCmb.getValue()
				});
				//unionLocalStore.load();
				unionLocalStore.load(function(records,operation,success) {
					if (success) {
						if (unionLocalStore.getCount() == 1) {
							var selectedRecord = unionLocalStore.getAt(0);
							var unionCombo = me.lookupReference('contractUnoinLocalCmb');
							unionCombo.select(selectedRecord);
							unionCombo.fireEvent('select',unionCombo,selectedRecord);
						}
					}
				});
				if (isGridListReload) {
					// To get min call setup list based on contractID
					oTRulestore.getProxy().setExtraParams({
						'contractId' : contractNameCmb.getValue()
					});
					oTRulestore.load();
				}
				 me.populateWorkZone(contractNameCmb.getSelectedRecord().get('contractType'));
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
				var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
				if (refreshBtn) {
					// enabling refresh button
					refreshBtn.setDisabled(false);
				}
			}
		},
		populateWorkZone : function(contractType) {
			var workZoneStore = this.getStore('workZoneComboList');
			if (contractType) {
				// To populate WORK zone List based on UnionLocalId and contractType
				workZoneStore.getProxy().setExtraParams({
					'contractType' : contractType,
					'unionLocalId' : 0
				});
				workZoneStore.load();
			}
		},
		onContractUnionLocalSelect : function(cmb, rec, eOpts) {
			var me = this;
			me.clearComboStore(false, true, true, false);
			var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
			var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');

			if (contractUnionCmb.getValue()) {
				// To populate Contract Union Schedule List based on
				// UnionLocalId
				contractUnionScheduleStore.getProxy().setExtraParams(
								{
									'contractUnionId' : contractUnionCmb.getValue()
								});
				contractUnionScheduleStore.load(function(records,operation,success) {
					if (success) {
						if (contractUnionScheduleStore.getCount() == 1) {
							var selectedRecord = contractUnionScheduleStore.getAt(0);
							var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
							scheduleCombo.select(selectedRecord);
							scheduleCombo.fireEvent('select',scheduleCombo,selectedRecord);
						}
					}
				});
			}
		},
		onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
			var me = this;
			me.clearComboStore(false, false, true, false);
			var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
			var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');

			if (contractUnionScheduleCmb.getValue()) {
				// To populate Contract Union Schedule Occupation
				// List based on scheduleId
				contractUnionScheduleOccStore.getProxy().setExtraParams(
								{
									'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
								});
				contractUnionScheduleOccStore.load( function(records,operation,success) {
					if (success) {
						if (contractUnionScheduleOccStore.getCount() == 1) {
							var selectedRecord = contractUnionScheduleOccStore.getAt(0);
							var occupationCombo = me.lookupReference('scheduleOccupationCmb');
							occupationCombo.select(selectedRecord);
							occupationCombo.fireEvent('select',occupationCombo,selectedRecord);
						}
					}
				});
			}
		},
		onDayTypeSelect : function(cmb, rec, eOpts) {
			// var dayTypeCmb = this.lookupReference('dayTypeCmb');
			var workStatusStore = this.getStore('dayTypeStatusComboList');
			workStatusStore.removeAll();
			this.lookupReference('workStatusDescriptionCmb').clearValue();
			var dayTypeCmb = this.lookupReference('dayTypeCmb');
			var contractType = this.lookupReference('txtContractType');
			if (contractType) {
				// To populate WORK zone List based on UnionLocalId
				// and contractType
				workStatusStore.getProxy().setExtraParams({
					'contractType' : contractType.getValue(),
					'workStatus' : dayTypeCmb.getValue()
				});
				workStatusStore.load();
			}
		},
		
		loadDependentComboStore : function(selectedRecord) {
			var me = this;
			var unionLocalStore = me.getStore('contractUnionComboListByContractId');
			if (selectedRecord.get('contractId') >= 0) {
			unionLocalStore.getProxy().setExtraParams({'contractId' : selectedRecord.get('contractId')});
			unionLocalStore.load(function(records,operation,success) {
				if (success) {
					if (selectedRecord.get('contractUnionId') >= 0) {
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						contractUnionScheduleStore.getProxy().setExtraParams({'contractUnionId' : selectedRecord.get('contractUnionId')});
						contractUnionScheduleStore.load(function(records,operation,success) {
							if (success) {
								if (selectedRecord.get('contractUnionScheduleId') >= 0) {
									var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
									contractUnionScheduleOccStore.getProxy().setExtraParams({'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')});
									contractUnionScheduleOccStore.load( function(records,operation,success) {
										if (success) {
											// load form data
											me.lookupReference('otRuleAssignmentForm').loadRecord(selectedRecord);
											Ext.MessageBox.hide();
										}
									});
								
								} else {
									// load form data
									me.lookupReference('otRuleAssignmentForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('otRuleAssignmentForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}  
			});
			} else {
				// load form data
				me.lookupReference('otRuleAssignmentForm').loadRecord(selectedRecord);
				Ext.MessageBox.hide();
			}
		},
		
		// Refreshing the grid data
		onRefreshBtnClick : function(btn) {
			this.loadOTRuleList(true);
			this.reloadGrid(this.lookupReference('otRuleAssignmentGrid'), this.lookupReference('otRuleAssignmentForm'));
		},
		
		// Reseting the form
		onClearBtnClick : function(btn) {
			var me = this;
			this.loadOTRuleList(false);
			me.resetFormFields(me.lookupReference('otRuleAssignmentForm'));
		},
		
				
		clearComboStore : function(isUnion, isSchedule, isOccCode, isWorkZone) {
			var me = this;
			if (isUnion) {
				var unionLocalStore = me.getStore('contractUnionComboListByContractId');
				unionLocalStore.removeAll();
				me.lookupReference('contractUnoinLocalCmb').clearValue();
			}
			if (isSchedule) {
				var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
				contractUnionScheduleStore.removeAll();
				me.lookupReference('contractUnoinScheduleCmb').clearValue();
			}
			if (isOccCode) {
				var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
				contractUnionScheduleOccStore.removeAll();
				me.lookupReference('scheduleOccupationCmb').clearValue();
			}
			if (isWorkZone) {
				var workZoneStore = me.getStore('workZoneComboList');
				workZoneStore.removeAll();
				me.lookupReference('workZoneCmb').clearValue();
			}
		},
		
		// On Grid Data selection populate detail form
		onGridRecordSelect : function(view, selectedRecord, item, index, event) {
			if (selectedRecord != undefined) {
				Helper.showProgressWin('Loading...','Please wait...');
				this.selectedGridRecord = selectedRecord;
				//Getting the current form object
				this.currentForm = this.lookupReference('otRuleAssignmentForm');
				// load dependent combo and record in form
				this.loadDependentComboStore(selectedRecord);
				// calling this mixin function to enable the toolbar
				// buttons like save/delete/duplicate
				this.enableButtonsOnRecordSelection(this.currentForm);
			}
		},
		
		
		/*function is called to save/delete/update/duplicate the form */
		submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
			//debugger;
			// add login user id
			formValues.updateUser = Helper.getLoginUserId();
			var me = this;
			//Validating form data
			if (!currentForm.isValid()) {
				return;
			}
			Ext.Ajax.setTimeout(120000);
			Ext.Ajax.request({
				url : currentForm.url,
				timeout: 120000, //120 seconds
				method : 'POST',
				jsonData : formValues,
				success : function(response) {
					try {
						var record = Ext.decode(response.responseText);
						if (record != undefined) {
							if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
								//debugger;
								if (currentGrid.modelName != undefined ) {
									if (isGridListRefresh == null || !isGridListRefresh) {
										var modelObj = Ext.create(currentGrid.modelName);
										// copy all record data to model object
										Ext.apply(modelObj.data,record);
										var uniqueFieldNameToSearch = modelObj.getIdProperty();
										var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
										me.updateStoreRecord(operation, record, currentGrid, currentForm,uniqueFieldNameToSearch,uniqueValueToSearch);
										me.loadOTRuleList(false);
									}
									else {
										// reload grid data if isGridListRefresh = true
										me.reloadGrid(currentGrid,	currentForm);
									}
								}
								else {
									//Hide the progress bar upon success of operation
									Ext.MessageBox.hide();
								}
						  }
						}
					} catch (ex) {
						//Hide the progress bar upon success of operation
						Ext.MessageBox.hide();
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

					}
				},
				failure : function(response) {
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					} else {
						Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				}
			});
		},
		
		//saving/updating the form
		onSaveBtnClick : function(btn) {
			debugger;
			this.currentForm = this.lookupReference('otRuleAssignmentForm');
			this.currentGrid = this.lookupReference('otRuleAssignmentGrid');
			
			var contractId = this.lookupReference('contractComboForOtRuleAssignment').getValue();
			var formFieldValues = this.currentForm.getValues();
			
			formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
			if(this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
				formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
			} else {
				formFieldValues.scheduleName = "";
			}
			formFieldValues.occupationCode = this.lookupReference('scheduleOccupationCmb').getRawValue();
			formFieldValues.otRuleName = this.lookupReference('otRuleCmb').getRawValue();
			formFieldValues.contractId = contractId;
			if (this.currentForm.isValid() && this.isValidContent()) {
				// update the record
				if (formFieldValues.otRuleAssignmentId != null && formFieldValues.otRuleAssignmentId != '') { 
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			}
		},
		
		isValidContent : function() {
			if (this.lookupReference('scheduleOccupationCmb').getRawValue().trim().length > 0) {
				if ((this.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (this.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
					Helper.showMessage('Error','If you select an occ code, you must select both the union and schedule before saving.',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			return true;
		},
		
		// used this viewmodel initialization function to disable the save
		// button when viewmodel is initializing
		initViewModel : function(viewModel) {
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
			if (saveBtn != undefined) {
				saveBtn.setDisabled(true);
			}
			if (refreshBtn != undefined) {
				refreshBtn.setDisabled(true);
			}
		}

});
