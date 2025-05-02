/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-viewctrl',
	currentRowIndex : null,
	currentColIndex : null,
	modifiedRecords : [],
	occIndex : 0,
	occIndexMax : 0,
	prevOccupationButton : 0,
	deleteOccupationBtn : '',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	requires : ['CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow', 
				'CapsPay.view.mainview.project.projectemployee.ExpenseWindow',
				 'CapsPay.model.project.ProjectEmployeeOccupation',
					'CapsPay.view.mainview.project.projectemployee.AgentSearchWindow'],
	newRecordId : '',
	isNewRecord : false,
	isProjectEmployeeSaveBtn : false,
	initViewModel : function(viewModel) {
		var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', this.getView())[0];
		if (clientEmpBtn != undefined) {
			clientEmpBtn.setDisabled(true);
		}
		var addToBatchBtn = Ext.ComponentQuery.query('button[text="Add-to-Batch"]', this.getView())[0];
		if (addToBatchBtn != undefined) {
			addToBatchBtn.setDisabled(true);
		}
	},

	onSelectedAllPEmployeeCheckBox : function(ct, column, e, t, eOpts) {
		var me = this;
		me.currentForm = me.lookupReference('projectEmployeeForm');
		var addToBatchBtn = Ext.ComponentQuery.query('button[text="Add to Batch"]', this.getView())[0];
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		me.currentForm.size > 1 ? saveBtn.disable() : saveBtn.enable();
	},

	onReimbursementsBtnClick : function(btn) {
		// To Open the Employee Expense search window
		var me = this;
		var expenseWindow = Ext.create('CapsPay.view.mainview.project.projectemployee.ExpenseWindow');
		var expenseController = expenseWindow.getController();
		expenseController.setExpenseWindowTrackingKeys();
		expenseController.lookupReference('txtProjectEmployeeId').setValue(me.lookupReference('txtProjectEmployeeId').getValue());
		var txtProjectEmployeeId = me.lookupReference('txtProjectEmployeeId').getValue();
		var expenseStore = expenseController.getStore('expenseWindowList');
		expenseStore.getProxy().setExtraParams({
			'projectEmployeeId' : txtProjectEmployeeId
		});
		expenseStore.load();
		//To Load Project Employee Occupations list in expense window
		var expenseOccupationStore = expenseController.getStore('expenseOccupationComboList');
		expenseOccupationStore.getProxy().setExtraParams({
			'projectEmployeeId' : txtProjectEmployeeId
		});
		expenseOccupationStore.load();
		// pass parent controller to pop up window
		expenseController.parentViewController = me;
	},

	onClientEmpBtnClick : function(btn) {
		var me = this;
		var txtLastName = me.lookupReference('txtLastName');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		// get tabPanel object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		if (txtLastName.getValue()) {
			// get the tabitem and remove it from tabpanel after eor change
			var clientEmployeeTab = Ext.ComponentQuery.query('client-clientemployee', tabPanel)[0];
			if (clientEmployeeTab != undefined) {
				tabPanel.remove(clientEmployeeTab);
			}
			// Write code here for Client Emp
			Helper.showScreen("Client Employees", "Client Employees", "table-icon", 'client-clientemployee', me, true, txtLastName.getValue());
			var clientEmployeeView = Ext.ComponentQuery.query('client-clientemployee')[0];

			var clientEmployeeViewController = clientEmployeeView.getController();
			var clientEmployeeListStore = clientEmployeeViewController.getStore('clientEmployeeList');
		}
	},

	onEOREmpBtnClick : function(btn) {
		var me = this;
		var eorEmployeeId = me.lookupReference('txtEorEmployeeId').getValue();
		var ssn = me.lookupReference('txtSSN').getValue();
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		if (eorEmployeeId && eorEmployeeId != 0) {
			// get the tabitem and remove it from tabpanel after eor change
			var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
			if (employeeTab != undefined) {
				tabPanel.remove(employeeTab);
			}
			// To opens Eor Employee screen
			Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false, eorEmployeeId);
			var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
			var employeeInquiryViewController = employeeInquiryView.getController();
			employeeInquiryViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
			employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
			employeeInquiryViewController.loadEorEmployeeData();
			employeeInquiryViewController.loadEorEmployeeDataNoteTabList();
			employeeInquiryViewController.lookupReference('empSearchCombo').setValue('SSN');
			employeeInquiryViewController.lookupReference('txtSSN').focus();
		} else {
			Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
		}
	},

	onProjectEmployeeViewRender : function() {
		var me = this;
		me.enableOrDisableButtons(true, true);
		me.onSelectProjectEmployeeData = 0;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var contractType = Helper.getCurrentProjectData().contractType;
		var contractComboStore = me.getStore('contractComboListForClient');

		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = me.getStore('projectEmployeesList');
		// load project combo based on client selection header combo
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isShowAllEmployees' : 0
			});
			store.load();
		}

		if (clientCmb.getValue()) {
			contractComboStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'contractType' : contractType,
				'projectId' : projectCmb.getValue()
			});
			contractComboStore.load();
		}

		me.setFieldValue();
		me.setOccupationFieldForm();
		var eorEmpBtn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', me.getView())[0];

		if (Helper.isClientUser()) {
			if (eorEmpBtn != undefined) {
				eorEmpBtn.hide();
			}
			if (clientEmpBtn != undefined) {
				clientEmpBtn.hide();
			}
		}
		if (!Permission.getIsMasterAdmin()) {
			if (!Permission.isUserAuthorized('EorEmployee', null) && !Permission.isUserAuthorized('EorEmployee_RO', null)) {
				if (eorEmpBtn != undefined) {
					eorEmpBtn.hide();
				}
			}
			if (!Permission.isUserAuthorized('EmEmployee', null) && !Permission.isUserAuthorized('EmEmployee_RO', null)) {
				if (clientEmpBtn != undefined) {
					clientEmpBtn.hide();
				}
			}
		}
	},

	onContractUnionLocalScheduleOccupationSelect : function(cmb, rec, eOpts) {
		var me = this;
		if (rec != null) {
			me.lookupReference('rateUnitsCmb').setValue(rec.get('rateUnits'));
			if (Helper.getCurrentProjectData().isForceZeroScale == 1) {
				me.lookupReference('txtPayRate').setValue('0.000000');
				me.lookupReference('txtHourlyOTRate').setValue('0.000000');

				me.lookupReference('txtDistantPayRate').setValue('0.000000');
				me.lookupReference('txtDistantHourlyOTRate').setValue('0.000000');
			} else {
				me.lookupReference('txtPayRate').setValue(rec.get('scaleRate'));
				me.lookupReference('txtHourlyOTRate').setValue(rec.get('hourlyScaleOtRate'));
				me.lookupReference('txtPayPremiumOTBasedOn').setValue('0.000000');

				me.lookupReference('txtDistantPayRate').setValue(rec.get('distantScaleRate'));
				me.lookupReference('txtDistantHourlyOTRate').setValue(rec.get('distantHourlyScaleOtRate'));
				me.lookupReference('txtDistantPayPremiumOTBasedOn').setValue('0.000000');
			}

			me.lookupReference('txtProductionFee').setValue(rec.get('scaleProdFee'));
			me.lookupReference('txtProductionFeeCap').setValue('0.00');
			me.lookupReference('productionFeeUnitsCmb').setValue(rec.get('scaleProdFeeUnits'));
			me.lookupReference('txtDistantProductionFee').setValue(rec.get('distantScaleProdFee'));
			me.lookupReference('txtDistantProductionFeeCap').setValue('0.00');

			me.setOTFields();

			me.lookupReference('txtGuaranteeDays').setValue(rec.get('guaranteeDays'));
			me.lookupReference('txtGuaranteeHours').setValue(rec.get('guaranteeHours'));
			me.lookupReference('txtDistantGuaranteeDays').setValue(rec.get('distantGuaranteeDays'));
			me.lookupReference('txtDistantGuaranteeHours').setValue(rec.get('distantGuaranteeHours'));
		}
	},

	enableOrDisableButtons : function(clientEmpBtn, eorEmpBtn) {
		var clientEmp = Ext.ComponentQuery.query('button[text="Client-Emp"]', this.getView())[0];
		var eorEmp = Ext.ComponentQuery.query('button[text="EOR-Emp"]', this.getView())[0];

		if (clientEmpBtn) {
			clientEmp.setDisabled(true);
		} else {
			clientEmp.setDisabled(false);
		}

		if (eorEmpBtn) {
			eorEmp.setDisabled(true);
		} else {
			eorEmp.setDisabled(false);
		}
	},

	onRateUnitSelect : function() {
		this.setOTFields();
	},

	setOTFields : function() {
		var me = this;
		var visPremPay = false;
		var visScaleOtPay = false;
		var visHourlyPay = false;
		var tempHideGtyInd = false;

		var contractUnoinSchedule = me.lookupReference('contractUnoinScheduleCmb');
		var rateUnits = me.lookupReference('rateUnitsCmb');

		if (contractUnoinSchedule.getSelectedRecord()) {
			if (contractUnoinSchedule.getSelectedRecord().get('isHideGuaranteeHours') == 1) {
				tempHideGtyInd = true;
			}
		}

		if (tempHideGtyInd) {
			var tempGty = contractUnoinSchedule.getSelectedRecord().get('guaranteeHours');
			if (tempGty > 24) {
				rateUnits.setValue('W');
			} else {
				if (rateUnits.getValue() == 'W') {
					rateUnits.setValue('D');
				}
			}
		}

		if (Helper.isCommercialClient() && Helper.isCommercialProject()) {
			if (contractUnoinSchedule.getSelectedRecord() != null && contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') == 1) {
				visScaleOtPay = true;
			} else {
				if ((Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().isIgnorePremiumOT == 1)) {
					visPremPay = true;
				}
			}
		} else {
			if (contractUnoinSchedule.getSelectedRecord()) {
				if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') != null) && (contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') == 1)) {
					visScaleOtPay = true;
				}
			}

			if ((rateUnits.getValue() != null) && (rateUnits.getValue() == 'W')) {
				visHourlyPay = true;
			}
		}

		if (!visPremPay) {
			me.lookupReference('isPayPremiumOTCb').setDisabled(false);
			me.lookupReference('txtPayPremiumOTBasedOn').setDisabled(false);
			me.lookupReference('txtDistantPayPremiumOTBasedOn').setDisabled(false);

			me.lookupReference('lblIsPayPremiumOT').show();
			me.lookupReference('isPayPremiumOTCb').show();
			me.lookupReference('lblPayPremiumOTBasedOn').show();
			me.lookupReference('txtPayPremiumOTBasedOn').show();
			me.lookupReference('txtDistantPayPremiumOTBasedOn').show();
		} else {
			me.lookupReference('isPayPremiumOTCb').setValue(false);
			me.lookupReference('isPayPremiumOTCb').setDisabled(true);
			me.lookupReference('txtPayPremiumOTBasedOn').setValue();
			me.lookupReference('txtPayPremiumOTBasedOn').setDisabled(true);
			me.lookupReference('txtDistantPayPremiumOTBasedOn').setValue('');
			me.lookupReference('txtDistantPayPremiumOTBasedOn').setDisabled(true);

			me.lookupReference('lblIsPayPremiumOT').hide();
			me.lookupReference('isPayPremiumOTCb').hide();
			me.lookupReference('hiddenPayPremiumOT').hide();
			me.lookupReference('lblPayPremiumOTBasedOn').hide();
			me.lookupReference('txtPayPremiumOTBasedOn').hide();
			me.lookupReference('txtDistantPayPremiumOTBasedOn').hide();
		}

		if (visScaleOtPay) {
			me.lookupReference('lblHourlyOTRate').show();
			me.lookupReference('txtHourlyOTRate').show();
			me.lookupReference('txtDistantHourlyOTRate').show();
		} else {
			me.lookupReference('lblHourlyOTRate').hide();
			me.lookupReference('txtHourlyOTRate').hide();
			me.lookupReference('txtHourlyOTRate').setValue(0.00);
			me.lookupReference('txtDistantHourlyOTRate').hide();
			me.lookupReference('txtDistantHourlyOTRate').setValue(0.00);
		}

		if (visHourlyPay) {
			me.lookupReference('lblHourlyPay').show();
			me.lookupReference('txtHourlyPayRate').show();
			me.lookupReference('txtDistantHourlyPayRate').show();
		} else {
			me.lookupReference('lblHourlyPay').hide();
			me.lookupReference('txtHourlyPayRate').hide();
			me.lookupReference('txtHourlyPayRate').setValue(0.00);
			me.lookupReference('txtDistantHourlyPayRate').hide();
			me.lookupReference('txtDistantHourlyPayRate').setValue(0.00);
		}

		var tempProdFeeInd = false;
		if (contractUnoinSchedule.getSelectedRecord()) {
			if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isPayProdFee') != null)) {
				if (contractUnoinSchedule.getSelectedRecord().get('isPayProdFee') == 1) {
					tempProdFeeInd = true;
				}
			}
		}
		if (tempProdFeeInd) {
			me.lookupReference('lblProdFee').show();
			me.lookupReference('txtProductionFee').show();
			me.lookupReference('txtDistantProductionFee').show();
			me.lookupReference('lblProdFeeUnits').show();
			me.lookupReference('productionFeeUnitsCmb').show();
			me.lookupReference('lblProdFeeCap').show();
			me.lookupReference('txtProductionFeeCap').show();
			me.lookupReference('txtDistantProductionFeeCap').show();
		} else {
			me.lookupReference('lblProdFee').hide();
			me.lookupReference('txtProductionFee').hide();
			me.lookupReference('txtProductionFee').setValue(0.00);
			me.lookupReference('txtDistantProductionFee').hide();
			me.lookupReference('txtDistantProductionFee').setValue(0.00);
			me.lookupReference('lblProdFeeUnits').hide();
			me.lookupReference('productionFeeUnitsCmb').hide();
			me.lookupReference('lblProdFeeCap').hide();
			me.lookupReference('txtProductionFeeCap').hide();
			me.lookupReference('txtProductionFeeCap').setValue(0.00);
			me.lookupReference('txtDistantProductionFeeCap').hide();
			me.lookupReference('txtDistantProductionFeeCap').setValue(0.00);
		}

		if (rateUnits.getValue() == 'D') {
			me.lookupReference('lblGtyHours').update('<br>Reg Day Min Call');
		} else {
			me.lookupReference('lblGtyHours').update('<br><br>Gty Hours');
		}

		if (tempHideGtyInd) {
			if (contractUnoinSchedule.getSelectedRecord().get('isExemptInd') == 1) {
				/*
				 * me.lookupReference('lblGtyHours').hide(); me.lookupReference('txtGuaranteeHours').hide(); me.lookupReference('txtDistantGuaranteeHours').hide();
				 */
			}
			if (rateUnits.getValue() == 'H') {
				me.lookupReference('txtGuaranteeHours').setValue(0.00);
				me.lookupReference('txtDistantGuaranteeHours').setValue(0.00);
			} else {
				if (contractUnoinSchedule.getSelectedRecord().get('isHideGuaranteeHours') == 1) {
					me.lookupReference('txtGuaranteeHours').setValue(contractUnoinSchedule.getSelectedRecord().get('guaranteeHours'));
					me.lookupReference('txtDistantGuaranteeHours').setValue(contractUnoinSchedule.getSelectedRecord().get('distantGuaranteeHours'));
				}
			}
		} else {
			if ((Helper.isCommercialClient()) || (rateUnits.getValue() == 'D') || (rateUnits.getValue() == 'W')) {
				me.lookupReference('lblGtyHours').show();
				me.lookupReference('txtGuaranteeHours').show();
				me.lookupReference('txtDistantGuaranteeHours').show();
			} else {
				me.lookupReference('lblGtyHours').show();
				me.lookupReference('txtGuaranteeHours').show();
				me.lookupReference('txtGuaranteeHours').setValue(0.00);
				me.lookupReference('txtDistantGuaranteeHours').show();
				me.lookupReference('txtDistantGuaranteeHours').setValue(0.00);
			}
		}
		if (rateUnits.getValue() == 'W') {
			me.lookupReference('lblGtyDays').show();
			me.lookupReference('txtGuaranteeDays').show();
			me.lookupReference('txtDistantGuaranteeDays').show();
		}
	},

	setOccupationFieldForm : function() {
		var me = this;
		me.setTrackingKeys();
		me.setOTFields();
	},

	onOcc0BtnClick : function() {
		this.onOccBtnClick(0);
	},
	onOcc1BtnClick : function() {
		this.onOccBtnClick(1);
	},
	onOcc2BtnClick : function() {
		this.onOccBtnClick(2);
	},
	onOcc3BtnClick : function() {
		this.onOccBtnClick(3);
	},
	onOcc4BtnClick : function() {
		this.onOccBtnClick(4);
	},
	onOcc5BtnClick : function() {
		this.onOccBtnClick(5);
	},
	onOcc6BtnClick : function() {
		this.onOccBtnClick(6);
	},
	onOcc7BtnClick : function() {
		this.onOccBtnClick(7);
	},

	onDeleteOccBtnClick : function() {
		this.deleteOcc('occDelete');
	},

	onBtnClick : function(btn) {
		var me = this;
		if (btn == 0) {
			me.onOcc0BtnClick();
		}
		if (btn == 1) {
			me.onOcc1BtnClick();
		}
		if (btn == 2) {
			me.onOcc2BtnClick();
		}
		if (btn == 3) {
			me.onOcc3BtnClick();
		}
		if (btn == 4) {
			me.onOcc4BtnClick();
		}
		if (btn == 5) {
			me.onOcc5BtnClick();
		}
		if (btn == 6) {
			me.onOcc6BtnClick();
		}
		if (btn == 7) {
			me.onOcc7BtnClick();
		}
	},

	deleteOcc : function(occDelete) {
		var me = this;
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');

		me.deleteOccupationBtn = occDelete;
		if ((me.occIndexMax == (me.occIndex)) && (me.modifiedRecords[me.occIndex] == undefined || me.modifiedRecords[me.occIndex].occupationId == '')) {
			// last one, not saved, so just adjust max
			me.occIndexMax--;
			me.occIndex--;
			// reset the fields from the prev index
			if (me.modifiedRecords[me.occIndex + 1] != undefined) {
				me.modifiedRecords.pop();
			}
			me.setOccButtons();
			me.onBtnClick(me.occIndex);
			me.deleteOccupationBtn = '';
		} else {
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to delete this occupation? If you click Yes, you will have to save the employee to complete the deletion.',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						// Showing the progress bar
						if (me.modifiedRecords[me.occIndex].data != undefined) {
							me.modifiedRecords[me.occIndex].data.deleted = 1;
							me.modifiedRecords[me.occIndex] = me.modifiedRecords[me.occIndex].data;
						}
						if (me.occIndex == 0) {
							occ0.disable();
						}
						if (me.occIndex == 1) {
							occ1.disable();
						}
						if (me.occIndex == 2) {
							occ2.disable();
						}
						if (me.occIndex == 3) {
							occ3.disable();
						}
						if (me.occIndex == 4) {
							occ4.disable();
						}
						if (me.occIndex == 5) {
							occ5.disable();
						}
						if (me.occIndex == 6) {
							occ6.disable();
						}
						if (me.occIndex == 7) {
							occ7.disable();
						}
					} else {
						return;
					}
				}
			});
		}
	},

	onOccBtnClick : function(btnValue) {
		var me = this;
		if (me.prevOccupationButton == null) {
			me.prevOccupationButton = btnValue;
		}
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');

		if (me.occupationRowValidate(btnValue)) {
			// load previous record before moving to new
			if (me.prevOccupationButton != null && me.prevOccupationButton != btnValue) {
				if (me.deleteOccupationBtn != 'occDelete') {
					me.modifiedRecords[me.prevOccupationButton] = me.lookupReference('projectemployeeoccupationform').getValues();
				}
				me.lookupReference('projectemployeeoccupationform').reset();
				me.prevOccupationButton = btnValue;
			}
			if (occ0.value == btnValue) {
				me.occIndex = 0;
				if (occ0.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ1.value == btnValue) {
				me.occIndex = 1;
				if (occ1.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ2.value == btnValue) {
				me.occIndex = 2;
				if (occ2.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ3.value == btnValue) {
				me.occIndex = 3;
				if (occ3.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ4.value == btnValue) {
				me.occIndex = 4;
				if (occ4.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ5.value == btnValue) {
				me.occIndex = 5;
				if (occ5.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ6.value == btnValue) {
				me.occIndex = 6;
				if (occ6.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			if (occ7.value == btnValue) {
				me.occIndex = 7;
				if (occ7.getText() == '+') {
					me.occIndexMax++;
				} else {

				}
			}
			me.setOccButtons();

			if (me.modifiedRecords[me.occIndex] != undefined) {
				var occupationModel = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation');
				if (me.modifiedRecords[me.occIndex].data == undefined) {
					Ext.apply(occupationModel.data, me.modifiedRecords[me.occIndex]);
				} else {
					Ext.apply(occupationModel.data, me.modifiedRecords[me.occIndex].data);
				}
				me.lookupReference('projectemployeeoccupationform').loadRecord(occupationModel);
				if(occupationModel.data.occInUse == 'true' || occupationModel.data.occInUse == true) {
					me.lookupReference('contractUnoinScheduleOccupationCmb').hide();
					me.lookupReference('contractUnionScheduleOccupationDspField').setValue(occupationModel.data.description)
					me.lookupReference('contractUnionScheduleOccupationDspField').show();
				} else {
					me.lookupReference('contractUnionScheduleOccupationDspField').hide();
					me.lookupReference('contractUnionScheduleOccupationDspField').setValue(occupationModel.data.description)
					me.lookupReference('contractUnoinScheduleOccupationCmb').show();
				}
				
			} else {
					var occupationModel = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation');
					if (me.modifiedRecords[me.occIndex] == undefined) {
						Ext.apply(occupationModel, me.modifiedRecords[me.occIndex]);
					} else {
						Ext.apply(occupationModel.data, me.modifiedRecords[me.occIndex].data);
					}
					if(occupationModel.data.projectEmployeeId == 0) {
						occupationModel.data.occupationId = null;
					}
					me.lookupReference('projectemployeeoccupationform').loadRecord(occupationModel);
					me.lookupReference('contractUnionScheduleOccupationDspField').hide();
					me.lookupReference('contractUnoinScheduleOccupationCmb').show();
			}
		}
	},

	setOccButtons : function() {
		var me = this;
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');
		var deleteOcc = me.lookupReference('deleteOcc');

		occ0.setText('1');
		occ0.show();
		if (me.occIndexMax >= 1) {
			occ1.setText("2");
			occ1.setHidden(false);
			occ1.show();

			deleteOcc.setHidden(false);
			deleteOcc.show();
			if (me.modifiedRecords != null || me.modifiedRecords[me.occIndex] != undefined) {
				// occ notsaved, only allow delete on last one
				if (me.occIndexMax != me.occIndex) {
					deleteOcc.setDisabled(true);
				} else {
					deleteOcc.setDisabled(false);
				}
			}
		} else {
			occ1.setText("+");
			occ1.setHidden(false);
			occ1.show();
			deleteOcc.setHidden(true);
		}

		if (me.occIndexMax >= 2) {
			occ2.setText("3");
			occ2.setHidden(false);
			occ2.show();
		} else {
			occ2.setText("+");
			if (me.occIndexMax == 1) {
				occ2.setHidden(false);
				occ2.show();
			} else {
				occ2.setHidden(true);
			}
		}

		if (me.occIndexMax >= 3) {
			occ3.setText("4");
			occ3.setHidden(false);
			occ3.show();
		} else {
			occ3.setText("+");
			if (me.occIndexMax == 2) {
				occ3.setHidden(false);
				occ3.show();
			} else {
				occ3.setHidden(true);
			}
		}

		if (me.occIndexMax >= 4) {
			occ4.setText("5");
			occ4.setHidden(false);
			occ4.show();
		} else {
			occ4.setText("+");
			if (me.occIndexMax == 3) {
				occ4.setHidden(false);
				occ4.show();
			} else {
				occ4.setHidden(true);
			}
		}

		if (me.occIndexMax >= 5) {
			occ5.setText("6");
			occ5.setHidden(false);
			occ5.show();
		} else {
			occ5.setText("+");
			if (me.occIndexMax == 4) {
				occ5.setHidden(false);
				occ5.show();
			} else {
				occ5.setHidden(true);
			}
		}

		if (me.occIndexMax >= 6) {
			occ6.setText("7");
			occ6.setHidden(false);
			occ6.show();
		} else {
			occ6.setText("+");
			if (me.occIndexMax == 5) {
				occ6.setHidden(false);
				occ6.show();
			} else {
				occ6.setHidden(true);
			}
		}

		if (me.occIndexMax >= 7) {
			occ7.setText("8");
			occ7.setHidden(false);
			occ7.show();
		} else {
			occ7.setText("+");
			if (me.occIndexMax == 6) {
				occ7.setHidden(false);
				occ7.show();
			} else {
				occ7.setHidden(true);
			}
		}
	},

	resetOccButtons : function() {
		var me = this;
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');
		var deleteOcc = me.lookupReference('deleteOcc');
		me.occIndex = 0;
		me.occIndexMax = 0;
		me.setOccButtons();
		me.onOcc0BtnClick();
		occ0.enable();
		occ1.enable();
		occ2.enable();
		occ3.enable();
		occ4.enable();
		occ5.enable();
		occ6.enable();
		occ7.enable();
		deleteOcc.setHidden(true);
	},

	hideOccButtons : function() {
		var me = this;
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');
		var deleteOcc = me.lookupReference('deleteOcc');

		occ0.setText("1");
		occ0.setHidden(false);
		occ1.setText("+");
		occ1.setHidden(false);
		occ2.setText("+");
		occ2.setHidden(true);
		occ3.setText("+");
		occ3.setHidden(true);
		occ4.setText("+");
		occ4.setHidden(true);
		occ5.setText("+");
		occ5.setHidden(true);
		occ6.setText("+");
		occ6.setHidden(true);
		occ7.setText("+");
		occ7.setHidden(true);
		deleteOcc.setHidden(true);
		occIndex = 0;
		occIndexMax = 1;
		occ0.toggle();
	},

	occupationRowValidate : function(btnValue) {
		var me = this;
		if (btnValue == 0) {
			return true;
		} else {
			if (me.deleteOccupationBtn == 'occDelete') {
				return true;
			} else {
				var contractUnoinSchedule = me.lookupReference('contractUnoinScheduleCmb');
				var occupation = me.lookupReference('contractUnoinScheduleOccupationCmb').getValue();
				var payRate = me.lookupReference('txtPayRate');
				var rateUnits = me.lookupReference('rateUnitsCmb');
				var isPayPremiumOT = me.lookupReference('isPayPremiumOTCb');
				var payPremiumOTBasedOn = me.lookupReference('txtPayPremiumOTBasedOn');
				var guaranteeDays = me.lookupReference('txtGuaranteeDays');
				var guaranteeHours = me.lookupReference('txtGuaranteeHours');

				if (occupation == null) {
					Helper.showMessage('Error', 'You must select occupation', null, Ext.MessageBox.ERROR);
					return false;
				}
				if (payRate.getRawValue().length < 1 || payRate.getValue() <= 0) {
					Helper.showMessage('Error', 'You must enter a pay rate', null, Ext.MessageBox.ERROR);
					return false;
				}
				if (rateUnits.getRawValue().length < 1) {
					Helper.showMessage('Error', 'You must select the pay units (H/D/W)', null, Ext.MessageBox.ERROR);
					return false;
				}

				if (rateUnits.getValue() == 'H') {
					if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayHourlyOnTimeCard'))) {
						Helper.showMessage('Error', 'You cannot pay employees as Hourly under this schedule', null, Ext.MessageBox.ERROR);
						rateUnits.focus();
						return false;
					} else {
						if ((guaranteeDays.getValue() > 0) && (contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayHourlyGuaranteesOnTimeCard'))) {
							Helper.showMessage('Error', 'You cannot specify an hourly guarantee under this schedule', null, Ext.MessageBox.ERROR);
							guaranteeHours.focus();
							return false;
						}
					}
				}

				if (rateUnits.getValue() == 'D') {
					if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayDailyOnTimeCard'))) {
						Helper.showMessage('Error', 'You cannot pay employees as Daily under this schedule', null, Ext.MessageBox.ERROR);
						rateUnits.focus();
						return false;
					}
				}

				if (rateUnits.getValue() == 'W') {
					if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayWeeklyOnTimeCard'))) {
						Helper.showMessage('Error', 'You cannot pay employees as Weekly under this schedule', null, Ext.MessageBox.ERROR);
						rateUnits.focus();
						return false;
					}
				}

				if (isPayPremiumOT.getValue()) {
					if (payPremiumOTBasedOn.getRawValue().length < 1) {
						Helper.showMessage('Error', 'You must enter Pay Premium OT Based On when Pay Premium OT is checked', null, Ext.MessageBox.ERROR);
						guaranteeDays.focus();
						return false;
					}
				} else {
					if ((payPremiumOTBasedOn.getRawValue().length > 0) && (payPremiumOTBasedOn.getRawValue() > 0)) {
						Helper.showMessage('Error', 'You must not enter Pay Premium OT Based On when Pay Premium OT is not checked', null, Ext.MessageBox.ERROR);
						guaranteeDays.focus();
						return false;
					}
				}

				if (rateUnits.getValue() == 'W') {
					if (guaranteeDays.getValue() < 1) {
						Helper.showMessage('Error', 'For a weekly rate, you must enter the guaranteed days', null, Ext.MessageBox.ERROR);
						guaranteeDays.focus();
						return false;
					}
				} else {
					guaranteeDays.setValue(0);
				}

				if (guaranteeHours.getRawValue().length < 1) {
					Helper.showMessage('Error', 'You must enter a valid number for guaranteed hours', null, Ext.MessageBox.ERROR);
					guaranteeHours.focus();
					return false;
				}

				if ((guaranteeHours.getValue() > 24) && ((rateUnits.getValue() == 'H') || (rateUnits.getValue() == 'D'))) {
					Helper.showMessage('Error', 'Must be Weekly when Guaranteed hours greater than 24', null, Ext.MessageBox.ERROR);
					rateUnits.focus();
					return false;
				} else if (((guaranteeHours.getValue() < 1) && (rateUnits.getValue() != 'H'))) {
					Helper.showMessage('Error', 'Must be Hourly when guaranteed hours less than 1', null, Ext.MessageBox.ERROR);
					rateUnits.focus();
					return false;
				}

				if ((guaranteeHours.getValue() < 24) && ((rateUnits.getValue() == 'W'))) {
					Helper.showMessage('Error', 'Cannot be Weekly when guaranteed hours less than 24', null, Ext.MessageBox.ERROR);
					rateUnits.focus();
					return false;
				}
			}
			return true;
		}
	},

	setFieldValue : function() {
		var me = this;
		if (Helper.getCurrentProjectData() != null) {
			me.lookupReference('hireLocationNameCmb').setValue(Helper.getCurrentProjectData().hireLocationId);
			me.lookupReference('cbAllowPayBelowScale').setValue(Helper.getCurrentProjectData().isAllowPayBelowScale);
			// As it should set up based on both contract and project setup
			/*if (Helper.getCurrentProjectData().startOfProducersWeek != null) {
				me.lookupReference('cbOnProducerWeek').setValue(true);
			} else {
				me.lookupReference('cbOnProducerWeek').setValue(false);
			}*/
		}
		if (Helper.isVenueClient()) {
			me.lookupReference('txtCardNumber').show();
			me.lookupReference('txtCardNumber').setValue();
		} else {
			me.lookupReference('txtCardNumber').hide();
			me.lookupReference('txtCardNumber').setValue("");
		}

		if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
			me.lookupReference('distanctOccpationFields').hide();
			me.lookupReference('distantTK').hide();
		}
	},

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		// clear dependent combo store
		me.clearComboStore(true, true, true);
		var contractNameCmb = me.lookupReference('contractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');

		if (!Ext.isEmpty(Helper.getCurrentProjectData().startOfProducersWeek) && contractNameCmb != null && contractNameCmb.selection.data.isApplyProducersWeek == 1) {
			me.lookupReference('cbOnProducerWeek').setValue(true);
		} else {
			me.lookupReference('cbOnProducerWeek').setValue(false);
		}

		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (unionLocalStore.getCount() == 1) {
						var selectedRecord = unionLocalStore.getAt(0);
						var unionCombo = me.lookupReference('contractUnoinLocalCmb');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select', unionCombo, selectedRecord);
					}
				}
			});
		}
	},

	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		// clear dependent combo store
		me.clearComboStore(false, true, true);
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');

		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select', scheduleCombo, selectedRecord);
					}
				}
			});
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true);
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');

		if (contractUnionScheduleCmb.getValue()) {
			me.setOTFields();
			me.lookupReference('cbOvertimeExempt').setValue(contractUnionScheduleCmb.getSelectedRecord().get('isExemptInd'));
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load(function(records, operation, success) {
				if (success) {
					if (contractUnionScheduleOccStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleOccStore.getAt(0);
						var occupationCombo = me.lookupReference('contractUnoinScheduleOccupationCmb');
						occupationCombo.select(selectedRecord);
						occupationCombo.fireEvent('select', occupationCombo, selectedRecord);
					}
				}
			});
		}
	},

	clearComboStore : function(isUnion, isSchedule, isOccCode) {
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
			me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		}
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			// Helper.showProgressWin('Loading...', 'Please wait...');
			var me = this;
			// store feeTypeId
			me.projectEmployeeId = selectedRecord.get('projectEmployeeId');

			me.currentForm = me.lookupReference('projectEmployeeForm');

			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.loadDependentComboStore(selectedRecord);
			me.enableButtonsOnRecordSelection(me.currentForm);
			me.enableOrDisableButtons(false, false);

			me.lookupReference('txtLastName').setReadOnly(true);
			me.lookupReference('txtFirstName').setReadOnly(true);
			me.lookupReference('txtSSN').setReadOnly(true);
			me.lookupReference('btnReimbursement').show();
			me.onSelectProjectEmployeeData = 1;
			var contractNameCmb = me.lookupReference('contractNameCmb');
			var contractNameCmbDspField = me.lookupReference('contractNameCmbDspField');

			var contractNameCmb = me.lookupReference('contractNameCmb');

			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
			var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', me.getView())[0];
			if (clientEmpBtn != undefined) {
				clientEmpBtn.setDisabled(false);
			}

			if (selectedRecord.get('occupationInUse') == 1) {
				contractNameCmb.hide();
				me.lookupReference('contractUnoinLocalCmb').hide();
				me.lookupReference('contractUnoinScheduleCmb').hide();
				contractNameCmbDspField.show();
				me.lookupReference('contractUnoinLocalCmbDspField').show();
				me.lookupReference('contractUnoinScheduleCmbDspField').show();
				contractNameCmbDspField.setValue(selectedRecord.get('contractName'));
				me.lookupReference('contractUnoinLocalCmbDspField').setValue(selectedRecord.get('unionId'));
				me.lookupReference('contractUnoinScheduleCmbDspField').setValue(selectedRecord.get('scheduleCode'));
			} else {
				contractNameCmb.show();
				me.lookupReference('contractUnoinLocalCmb').show();
				me.lookupReference('contractUnoinScheduleCmb').show();
				contractNameCmbDspField.hide();
				me.lookupReference('contractUnoinLocalCmbDspField').hide();
				me.lookupReference('contractUnoinScheduleCmbDspField').hide();
				contractNameCmbDspField.setValue('');
				me.lookupReference('contractUnoinLocalCmbDspField').setValue('');
				me.lookupReference('contractUnoinScheduleCmbDspField').setValue('');
			}

			if (selectedRecord.get('isContractActive') == 0) {
				contractNameCmb.hide();
				contractNameCmbDspField.show();
				contractNameCmbDspField.setValue(selectedRecord.get('contractName'));
				if (saveBtn != undefined) {
					saveBtn.setDisabled(true);
				}
				if (deleteBtn != undefined && selectedRecord.length > 1) {
					deleteBtn.setDisabled(true);
				}
			} else {
				if (saveBtn != undefined && selectedRecord.length > 1) {
					saveBtn.setDisabled(false);
				}
				if (deleteBtn != undefined) {
					deleteBtn.setDisabled(false);
				}
			}

			me.modifiedRecords = [];
			var occ0 = me.lookupReference('occ0');
			var occ1 = me.lookupReference('occ1');
			var occ2 = me.lookupReference('occ2');
			var occ3 = me.lookupReference('occ3');
			var occ4 = me.lookupReference('occ4');
			var occ5 = me.lookupReference('occ5');
			var occ6 = me.lookupReference('occ6');
			var occ7 = me.lookupReference('occ7');
			var projectEmployeeOccupationStore = me.getStore('occupationListStore');
			projectEmployeeOccupationStore.getProxy().setExtraParams({
				projectEmployeeId : selectedRecord.get('projectEmployeeId')
			});
			me.lookupReference('projectemployeeoccupationform').reset();
			projectEmployeeOccupationStore.load(function(records, operation, success) {
				if (success) {
					Ext.MessageBox.hide();
					if (records.length > 0) {
						var occMax = records.length - 1;
						me.modifiedRecords = records;
						// populate the occupation list
						me.lookupReference('projectemployeeoccupationform').reset();
						for (var i = 0; i < me.modifiedRecords.length; i++ ) {
							var occupationModel = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation');
							Ext.apply(occupationModel.data, me.modifiedRecords[i].data);
							
							if(occupationModel.data.occInUse == 'true' || occupationModel.data.occInUse == true) {
								me.lookupReference('contractUnoinScheduleOccupationCmb').hide();
								me.lookupReference('contractUnionScheduleOccupationDspField').setValue(occupationModel.data.description)
								me.lookupReference('contractUnionScheduleOccupationDspField').show();
							} else {
								me.lookupReference('contractUnionScheduleOccupationDspField').hide();
								me.lookupReference('contractUnoinScheduleOccupationCmb').show();
							
							}
							me.lookupReference('projectemployeeoccupationform').loadRecord(occupationModel);
							break;
						}
						me.occIndexMax = occMax;
						occ0.enable();
						occ1.enable();
						occ2.enable();
						occ3.enable();
						occ4.enable();
						occ5.enable();
						occ6.enable();
						occ7.enable();
						me.occIndex = 0;
						me.setOccButtons();
					}
				}
			});
		}
	},

	loadDependentComboStore : function(selectedRecord) {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (selectedRecord.get('contractId')) {
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : selectedRecord.get('contractId')
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (selectedRecord.get('contractUnionId')) {
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						contractUnionScheduleStore.getProxy().setExtraParams({
							'contractUnionId' : selectedRecord.get('contractUnionId')
						});
						contractUnionScheduleStore.load(function(records, operation, success) {
							if (success) {
								if (selectedRecord.get('contractUnionScheduleId')) {
									var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
									contractUnionScheduleOccStore.getProxy().setExtraParams({
										'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')
									});
									contractUnionScheduleOccStore.load(function(records, operation, success) {
										if (success) {
											// load form data
											me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
											if (!Ext.isEmpty(Helper.getCurrentProjectData().startOfProducersWeek) && selectedRecord.get('isApplyProducersWeek') == 1) {
												me.lookupReference('cbOnProducerWeek').setValue(true);
											} else {
												me.lookupReference('cbOnProducerWeek').setValue(false);
											}
											if (me.onSelectProjectEmployeeData = 0) {
												me.setOTFields();
											}
											Ext.MessageBox.hide();
										}
									});
								} else {
									// load form data
									me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},

	loadAllDependentComboStore : function(selectedRecord, window) {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (selectedRecord.get('contractId')) {
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : selectedRecord.get('contractId')
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					if (window != undefined) {
						window.destroy();
					}
					if (selectedRecord.get('contractUnionId')) {
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						contractUnionScheduleStore.getProxy().setExtraParams({
							'contractUnionId' : selectedRecord.get('contractUnionId')
						});
						contractUnionScheduleStore.load(function(records, operation, success) {
							if (success) {
								if (selectedRecord.get('contractUnionScheduleId')) {
									var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
									contractUnionScheduleOccStore.getProxy().setExtraParams({
										'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')
									});
									contractUnionScheduleOccStore.load(function(records, operation, success) {
										if (success) {
											// load form data
											me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
											if (!Ext.isEmpty(Helper.getCurrentProjectData().startOfProducersWeek) && selectedRecord.get('isApplyProducersWeek') == 1) {
												me.lookupReference('cbOnProducerWeek').setValue(true);
											} else {
												me.lookupReference('cbOnProducerWeek').setValue(false);
											}
											me.setOTFields();
											Ext.MessageBox.hide();
										}
									});
								} else {
									// load form data
									me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}
						});
					} else {
						// load form data
						me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
						Ext.MessageBox.hide();
					}
				}
			});
		} else {
			// load form data
			me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onLookupEmployeeBtnClick();
		}
	},

	onLookupEmployeeBtnClick : function(btn) {
		// To Open the Employee search window
		var me = this;
		var lookupEmployeeSearchWindow = Ext.create('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow');
		var lookupEmployeeSearchViewController = lookupEmployeeSearchWindow.getController();
		var txtLastName = me.lookupReference('txtLastName').getValue();
		var txtFirstName = me.lookupReference('txtFirstName').getValue();
		var txtSSN = me.lookupReference('txtSSN').getValue();
		if (txtSSN != null && txtSSN != '') {
			txtSSN = txtSSN.replace(/-/g, "");
		}
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		
		lookupEmployeeSearchViewController.lookupReference('txtLastName').setValue(me.lookupReference('txtLastName').getValue());
		lookupEmployeeSearchViewController.lookupReference('txtFirstName').setValue(me.lookupReference('txtFirstName').getValue());
		lookupEmployeeSearchViewController.lookupReference('txtSSN').setValue(me.lookupReference('txtSSN').getValue());
		var lookupEmployeeSearchStore = lookupEmployeeSearchViewController.getStore('lookupEmployeeSearchList');
		lookupEmployeeSearchStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue(),
			'projectId' : projectCmb.getValue(),
			'lastName' : txtLastName,
			'firstName' : txtFirstName,
			'sscn' : txtSSN,
			'eorId' : Helper.getEorId()
		});
		lookupEmployeeSearchStore.load(function(records, operation, success) {
			if (success) {
				var txtSSN = me.lookupReference('txtSSN');
				var txtLastName = me.lookupReference('txtLastName');
				var txtFirstName = me.lookupReference('txtFirstName');
				
				if (lookupEmployeeSearchStore.getCount() == 1) {
					var selectedRecord = lookupEmployeeSearchStore.getAt(0);
					txtLastName.setValue(selectedRecord.get('lastName'));
					txtFirstName.setValue(selectedRecord.get('firstName'));
					txtSSN.setValue(selectedRecord.get('sscn'));
					me.lookupReference('txtEmployeeId').setValue(selectedRecord.get('clientEmployeeId'));
					me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
					me.lookupReference('txtEorEmployeeTypeId').setValue(selectedRecord.get('employeeTypeId'));
					me.checkProjectEmployeeExistOrNot(selectedRecord, lookupEmployeeSearchViewController);
					// lookupEmployeeSearchWindow.destroy();
				} else if (lookupEmployeeSearchStore.getCount() == 0) {
					lookupEmployeeSearchWindow.destroy();
					if (txtSSN.getValue() != null && txtSSN.getValue() != '') {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (txtLastName.getValue() != null && txtLastName.getValue() != '') {
						Helper.showMessage('No Employee', 'No Employee with this Last Name ' + txtLastName.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (txtFirstName.getValue() != null && txtFirstName.getValue() != '') {
						Helper.showMessage('No Employee', 'No Employee with this First Name ' + txtFirstName.getValue() + '.', null, Ext.MessageBox.ERROR);
					}
				}
			}
		});
		// pass parent controller to pop up window
		lookupEmployeeSearchViewController.parentViewController = me;
	},

	checkProjectEmployeeExistOrNot : function(selectedRecord, me) {
		var me = this;
		var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var params = {
			projectId : projectId,
			clientEmployeeId : selectedRecord.get('clientEmployeeId')
		};
		me.sendAjaxRequestForProjectEmployeeData('projectEmployeeController/getProjectEmployeeSearchByLookUp', params);
	},

	sendAjaxRequestForProjectEmployeeData : function(serviceUrl, paramsObject) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var employeeSearchView = Ext.ComponentQuery.query('lookupEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					var result = Ext.decode(response.responseText);
					if (result.length > 0) {
						if (result[0].projectEmployeeId != null) {
							result[0].updateDatetime = Ext.util.Format.date(new Date(result[0].updateDatetime), Helper.getDefaultDateTimeFormat());

							var projectEmployeeDataRecord = Ext.create('CapsPay.model.project.ProjectEmployee', {});
							Ext.apply(projectEmployeeDataRecord.data, result[0]);
							me.loadOccupationList(projectEmployeeDataRecord);
						}
					}
					Ext.MessageBox.hide();
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	loadOccupationList : function(selectedRecord) {
		var me = this;
		// Getting the current form object
		Helper.showProgressWin('Loading...', 'Please wait...');
		// store feeTypeId
		me.projectEmployeeId = selectedRecord.get('projectEmployeeId');

		me.currentForm = me.lookupReference('projectEmployeeForm');

		// load record in form
		me.currentForm.loadRecord(selectedRecord);
		// calling this mixin function to enable the toolbar
		// buttons like save/delete/duplicate
		me.loadDependentComboStore(selectedRecord);
		me.enableButtonsOnRecordSelection(me.currentForm);
		me.enableOrDisableButtons(false, false);

		me.lookupReference('txtLastName').setReadOnly(true);
		me.lookupReference('txtFirstName').setReadOnly(true);
		me.lookupReference('txtSSN').setReadOnly(true);
		me.lookupReference('btnReimbursement').show();
		
		if (selectedRecord.get('occupationInUse') == 1) {
			me.lookupReference('contractNameCmb').hide();
			me.lookupReference('contractUnoinLocalCmb').hide();
			me.lookupReference('contractUnoinScheduleCmb').hide();
			me.lookupReference('contractNameCmbDspField').show();
			me.lookupReference('contractUnoinLocalCmbDspField').show();
			me.lookupReference('contractUnoinScheduleCmbDspField').show();
			me.lookupReference('contractNameCmbDspField').setValue(selectedRecord.get('contractName'));
			me.lookupReference('contractUnoinLocalCmbDspField').setValue(selectedRecord.get('unionId'));
			me.lookupReference('contractUnoinScheduleCmbDspField').setValue(selectedRecord.get('scheduleCode'));
		} else {
			me.lookupReference('contractNameCmb').show();
			me.lookupReference('contractUnoinLocalCmb').show();
			me.lookupReference('contractUnoinScheduleCmb').show();
			me.lookupReference('contractNameCmbDspField').hide();
			me.lookupReference('contractUnoinLocalCmbDspField').hide();
			me.lookupReference('contractUnoinScheduleCmbDspField').hide();
			me.lookupReference('contractNameCmbDspField').setValue('');
			me.lookupReference('contractUnoinLocalCmbDspField').setValue('');
			me.lookupReference('contractUnoinScheduleCmbDspField').setValue('');
		}
		
		var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', me.getView())[0];

		if (clientEmpBtn != undefined) {
			clientEmpBtn.setDisabled(false);
		}
		me.modifiedRecords = [];
		var occ0 = me.lookupReference('occ0');
		var occ1 = me.lookupReference('occ1');
		var occ2 = me.lookupReference('occ2');
		var occ3 = me.lookupReference('occ3');
		var occ4 = me.lookupReference('occ4');
		var occ5 = me.lookupReference('occ5');
		var occ6 = me.lookupReference('occ6');
		var occ7 = me.lookupReference('occ7');
		var projectEmployeeOccupationStore = me.getStore('occupationListStore');
		projectEmployeeOccupationStore.getProxy().setExtraParams({
			projectEmployeeId : selectedRecord.get('projectEmployeeId')
		});
		me.lookupReference('projectemployeeoccupationform').reset();
		projectEmployeeOccupationStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (records.length > 0) {
					var occMax = records.length - 1;
					me.modifiedRecords = records;
					// populate the occupation list
					me.lookupReference('projectemployeeoccupationform').reset();
					for (var i = 0; i < me.modifiedRecords.length; i++ ) {
						var occupationModel = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation');
						Ext.apply(occupationModel.data, me.modifiedRecords[i].data);
						if(occupationModel.data.occInUse == 'true' || occupationModel.data.occInUse == true) {
							me.lookupReference('contractUnoinScheduleOccupationCmb').hide();
							me.lookupReference('contractUnionScheduleOccupationDspField').setValue(occupationModel.data.description)
							me.lookupReference('contractUnionScheduleOccupationDspField').show();
						} else {
							me.lookupReference('contractUnionScheduleOccupationDspField').hide();
							me.lookupReference('contractUnoinScheduleOccupationCmb').show();
						
						}
						me.lookupReference('projectemployeeoccupationform').loadRecord(occupationModel);
						break;
					}
					me.occIndexMax = occMax;
					occ0.enable();
					occ1.enable();
					occ2.enable();
					occ3.enable();
					occ4.enable();
					occ5.enable();
					occ6.enable();
					occ7.enable();
					me.occIndex = 0;
					me.setOccButtons();
				}
			}
		});
	},

	checkContractUnionScheduleInUse : function() {
		var me = this;
		me.lookupReference('contractNameCmb').show();
		me.lookupReference('contractUnoinLocalCmb').show();
		me.lookupReference('contractUnoinScheduleCmb').show();
		me.lookupReference('contractNameCmbDspField').hide();
		me.lookupReference('contractUnoinLocalCmbDspField').hide();
		me.lookupReference('contractUnoinScheduleCmbDspField').hide();
		me.lookupReference('contractNameCmbDspField').setValue('');
		me.lookupReference('contractUnoinLocalCmbDspField').setValue('');
		me.lookupReference('contractUnoinScheduleCmbDspField').setValue('');
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(this.lookupReference('projectEmployeeForm'));
		me.lookupReference('txtLastName').setReadOnly(false);
		me.lookupReference('txtFirstName').setReadOnly(false);
		me.lookupReference('txtSSN').setReadOnly(false);
		me.checkContractUnionScheduleInUse();
		me.clearComboStore(true, true, true);
		me.enableOrDisableButtons(true, true);
		me.initViewModel();
		me.setFieldValue();
		me.setOTFields();
		this.lookupReference('lblGtyHours').update('<br><br>Gty Hours');
		me.lookupReference('btnReimbursement').hide();
		me.modifiedRecords.length = 0;
		me.modifiedRecords = [];
		me.resetOccButtons();
		me.onSelectProjectEmployeeData = 0;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(false);
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('projectEmployeeGrid'), me.lookupReference('projectEmployeeForm'));
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var contractType = Helper.getCurrentProjectData().contractType;
		var contractComboStore = me.getStore('contractComboListForClient');

		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		if (clientCmb.getValue()) {
			contractComboStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'contractType' : contractType,
				'projectId' : projectCmb.getValue()
			});
			contractComboStore.load();
		}
		
		me.checkContractUnionScheduleInUse();
		me.clearComboStore(true, true, true);
		me.enableOrDisableButtons(true, true);
		me.initViewModel();
		me.setFieldValue();
		me.setOTFields();
		this.lookupReference('lblGtyHours').update('<br><br>Gty Hours');
		me.lookupReference('btnReimbursement').hide();
		me.modifiedRecords.length = 0;
		me.modifiedRecords = [];
		me.resetOccButtons();
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(false);
		}
	},

	reloadGrid : function(currentGrid, currentForm) { // onRefreshBtnClick
		var me = this;
		me.onSelectProjectEmployeeData = 0;
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		// disbale refresh button
		if (refreshBtn != undefined) {
			refreshBtn.disable();
		}
		currentForm.reset();
		me.lookupReference('txtLastName').setReadOnly(false);
		me.lookupReference('txtFirstName').setReadOnly(false);
		me.lookupReference('txtSSN').setReadOnly(false);
		// Disabling the buttons like delete and duplicate when list reload
		me.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if (currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			currentGrid.getStore().clearFilter();
			// enable refresh button
			currentGrid.getStore().load(function() {
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
			});
		} else {
			currentGrid.getStore().clearFilter();
			currentGrid.getStore().load(function() {
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
			});
		}
	},

	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('projectEmployeeForm');
		me.currentGrid = me.lookupReference('projectEmployeeGrid');
		var count  = me.lookupReference('projectEmployeeGrid').getSelection().length;
		var formFieldValues = me.prepareRequestObject();
		//formFieldValues.timecardTypeId = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('timeCardTypeId');
		// Mixin - function to save the form
		var validf = 0;
		if (count > 1) {
			validf = 1;
		} else {
			if(me.currentForm.isValid() && me.occupationRowValidate()){
				validf = 1;
			}
		}
		if (validf == 1) {
			if (formFieldValues.projectEmployeeId != null && formFieldValues.projectEmployeeId != '') { // update the record
				me.submitFormDetails(Helper.CREATE_OPERATION, me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.submitFormDetails(Helper.CREATE_OPERATION, me.currentGrid, me.currentForm, formFieldValues, true);
			}
			me.modifiedRecords = [];
			me.resetOccButtons();
			this.lookupReference('lblGtyHours').update('<br><br>Gty Hours');
			me.lookupReference('btnReimbursement').hide();
			me.lookupReference('txtLastName').setReadOnly(false);
			me.lookupReference('txtFirstName').setReadOnly(false);
			me.lookupReference('txtSSN').setReadOnly(false);
			me.checkContractUnionScheduleInUse();
		}
	},
	
	prepareRequestObject : function() {
		var me = this;
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		me.currentForm = me.lookupReference('projectEmployeeForm');
		me.currentGrid = me.lookupReference('projectEmployeeGrid');
		var selectedRecords = me.lookupReference('projectEmployeeGrid').getSelectionModel().getSelection();
		var count  = me.lookupReference('projectEmployeeGrid').getSelection().length;
		var batchHeaderCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var contractNameCmb = me.lookupReference('contractNameCmb');
		var formValuesList = [];
		if(count > 1) {
			for(var i = 0; i < selectedRecords.length; i++) {
				var formVal = {};
				formVal.contractId = selectedRecords[i].data.contractId;
				formVal.isSickTimeAccrual = selectedRecords[i].data.isSickTimeAccrual;
				formVal.contractUnionId = selectedRecords[i].data.contractUnionId;
				formVal.unionId = selectedRecords[i].data.unionId;
				// schedule
				formVal.contractUnionScheduleId = selectedRecords[i].data.contractUnionScheduleId;
				formVal.scheduleCode = selectedRecords[i].data.scheduleCode;
				formVal.occupationCode = selectedRecords[i].data.occupationCode;
				formVal.contractUnionScheduleOccupationId = selectedRecords[i].data.contractUnionScheduleOccupationId;
				formVal.projectId = headerProjectCombo.getValue();
				formVal.clientId = Helper.getCurrentClientData().clientId;
				formVal.batchId = batchHeaderCmb.getValue();
				formVal.clientEmployeeId = selectedRecords[i].data.clientEmployeeId;
				formVal.eorEmployeeId = selectedRecords[i].data.eorEmployeeId;
				formVal.eorEmployeeTypeId = selectedRecords[i].data.eorEmployeeTypeId;
				formVal.firstName = selectedRecords[i].data.firstName;
				formVal.hireLocationId = selectedRecords[i].data.hireLocationId;
				formVal.isActive = selectedRecords[i].data.isActive;
				formVal.isAllowPayBelowScale = selectedRecords[i].data.isAllowPayBelowScale;
				formVal.isOnProducerWeek = selectedRecords[i].data.isOnProducerWeek;
				formVal.isOverTimeExempt = selectedRecords[i].data.isOverTimeExempt;
				formVal.isPayExpenseSepCheck = selectedRecords[i].data.isPayExpenseSepCheck;
				formVal.isPayToAgent = selectedRecords[i].data.isPayToAgent;
				formVal.isSickTimeAccrual = selectedRecords[i].data.isSickTimeAccrual;
				formVal.lastName = selectedRecords[i].data.lastName;
				formVal.notes = selectedRecords[i].data.notes;
				formVal.projectEmployeeId = selectedRecords[i].data.projectEmployeeId;
				formVal.ssn = selectedRecords[i].data.ssn;
				formVal.updateCount = selectedRecords[i].data.updateCount;
				formVal.updateUser = Helper.getLoginUserId();
				formVal.eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
				formVal.deleted = 0;
				formVal.timecardTypeId = selectedRecords[i].data.timecardTypeId;
				var projectEmployeeOccupationDtoList = [];
				var projectEmpOccupation = {};
				projectEmpOccupation.contractUnionScheduleOccupationId = selectedRecords[i].data.contractUnionScheduleOccupationId;
				projectEmpOccupation.distantGuaranteeDays = selectedRecords[i].data.distantGuaranteeDays;
				projectEmpOccupation.distantGuaranteeHours = selectedRecords[i].data.distantGuaranteeHours;
				projectEmpOccupation.distantHourlyOTRate = selectedRecords[i].data.distantHourlyOTRate;
				projectEmpOccupation.distantHourlyPayRate = selectedRecords[i].data.distantHourlyPayRate;
				projectEmpOccupation.distantPayPremiumOTBasedOn = selectedRecords[i].data.distantPayPremiumOTBasedOn;
				projectEmpOccupation.distantPayRate = selectedRecords[i].data.distantPayRate;
				projectEmpOccupation.distantProductionFee = selectedRecords[i].data.distantProductionFee;
				projectEmpOccupation.distantProductionFeeCap = selectedRecords[i].data.distantProductionFeeCap;
				projectEmpOccupation.distantTk1Default = selectedRecords[i].data.distantTk1Default;
				projectEmpOccupation.distantTk2Default = selectedRecords[i].data.distantTk2Default;
				projectEmpOccupation.distantTk3Default = selectedRecords[i].data.distantTk3Default;
				projectEmpOccupation.distantTk4Default = selectedRecords[i].data.distantTk4Default;
				projectEmpOccupation.distantTk5Default = selectedRecords[i].data.distantTk5Default;
				projectEmpOccupation.distantTk6Default = selectedRecords[i].data.distantTk6Default;
				projectEmpOccupation.distantTk7Default = selectedRecords[i].data.distantTk7Default;
				projectEmpOccupation.distantTk8Default = selectedRecords[i].data.distantTk8Default;
				projectEmpOccupation.distantTk9Default = selectedRecords[i].data.distantTk9Default;
				projectEmpOccupation.distantTk10Default = selectedRecords[i].data.distantTk01Default;
				projectEmpOccupation.guaranteeDays = selectedRecords[i].data.guaranteeDays;
				projectEmpOccupation.guaranteeHours = selectedRecords[i].data.guaranteeHours;
				projectEmpOccupation.hourlyOTRate = selectedRecords[i].data.hourlyOTRate;
				projectEmpOccupation.hourlyPayRate = selectedRecords[i].data.hourlyPayRate;
				projectEmpOccupation.occupationId = selectedRecords[i].data.occupationId;
				projectEmpOccupation.payPremiumOTBasedOn = selectedRecords[i].data.payPremiumOTBasedOn;
				projectEmpOccupation.payRate = selectedRecords[i].data.payRate;
				projectEmpOccupation.projectEmployeeId = selectedRecords[i].data.projectEmployeeId;
				projectEmpOccupation.rateUnits = selectedRecords[i].data.rateUnits;
				projectEmpOccupation.tk1Default = selectedRecords[i].data.tk1Default;
				projectEmpOccupation.tk2Default = selectedRecords[i].data.tk2Default;
				projectEmpOccupation.tk3Default = selectedRecords[i].data.tk3Default;
				projectEmpOccupation.tk4Default = selectedRecords[i].data.tk4Default;
				projectEmpOccupation.tk5Default = selectedRecords[i].data.tk5Default;
				projectEmpOccupation.tk6Default = selectedRecords[i].data.tk6Default;
				projectEmpOccupation.tk7Default = selectedRecords[i].data.tk7Default;
				projectEmpOccupation.tk8Default = selectedRecords[i].data.tk8Default;
				projectEmpOccupation.tk9Default = selectedRecords[i].data.tk9Default;
				projectEmpOccupation.tk10Default = selectedRecords[i].data.tk10Default;
				projectEmpOccupation.updateCount = selectedRecords[i].data.updateCount;
				projectEmployeeOccupationDtoList.push(projectEmpOccupation);
				formVal.projectEmployeeOccupationDtoList = projectEmployeeOccupationDtoList;
				formValuesList.push(formVal);
			}
		} else {
			var projectEmployeeForm = me.lookupReference('projectemployeesform').getValues();
			var formValues = projectEmployeeForm;
			var contractNameCmb = me.lookupReference('contractNameCmb');
			formValues.contractId = contractNameCmb.getValue();
			if (contractNameCmb.getSelectedRecord()) {
				formValues.isSickTimeAccrual = contractNameCmb.getSelectedRecord().get('isSickTimeAccrual');
			}
			// Union
			formValues.contractUnionId = me.lookupReference('contractUnoinLocalCmb').getValue();
			formValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
			// schedule
			formValues.contractUnionScheduleId = me.lookupReference('contractUnoinScheduleCmb').getValue();
			formValues.scheduleCode = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
			formValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue();
			formValues.contractUnionScheduleOccupationId = me.lookupReference('contractUnoinScheduleOccupationCmb').getValue();
			formValues.projectId = headerProjectCombo.getValue();
			formValues.clientId = Helper.getCurrentClientData().clientId;
			formValues.batchId = batchHeaderCmb.getValue();
			formValues.updateUser = Helper.getLoginUserId();
			formValues.eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
			formValues.deleted = 0;
			formValues.timecardTypeId = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('timeCardTypeId');

			var projectEmployeeOccupationDtoList = [];
			if (me.prevOccupationButton != null && me.modifiedRecords[me.prevOccupationButton] == undefined) {
				me.modifiedRecords[me.prevOccupationButton] = me.lookupReference('projectemployeeoccupationform').getValues();
			} else {
				if (me.modifiedRecords[me.prevOccupationButton].deleted != 1) {
					me.modifiedRecords[me.prevOccupationButton] = me.lookupReference('projectemployeeoccupationform').getValues();
				}
			}
			me.modifiedRecords.forEach(function(record) {
				if (record.data != undefined) {
					record.data.updateDatetime = null;
					if (record.data.deleted == undefined) {
						record.data.deleted = 0;
					}
					if (record.data.updateCount == '') {
						record.updateCount = 0;
					}
					if (record.data.occupationId == '') {
						record.occupationId = 0;
					}
					record.data.hourlyPayRate = record.data.payRate;
					projectEmployeeOccupationDtoList.push(record.data);
				} else {
					record.updateDatetime = null;
					if (record.deleted == undefined) {
						record.deleted = 0;
					}
					if (record.updateCount == '') {
						record.updateCount = 0;
					}
					if (record.occupationId == '') {
						record.occupationId = 0;
					}
					record.hourlyPayRate = record.payRate;
					projectEmployeeOccupationDtoList.push(record);
				}
			});
			formValues.projectEmployeeOccupationDtoList = projectEmployeeOccupationDtoList;
			// return formValues;
			formValuesList.push(formValues);
		}
		return formValuesList;
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var selectedRecord = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		formValues.eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var me = this;
		// Validating form data
		var count = formValues.length;
		var validf = 0;
		if (count > 1) {
			validf = 1;
		} else {
			if (!currentForm.isValid()) {
				return;
			}
		}

		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var recordList = Ext.decode(response.responseText);
					if(recordList.length > 0) {
						var record = recordList[0];
					}
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									me.reloadGrid(currentGrid, currentForm);
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									if (Helper.getBatchId() > 0 || Helper.getBatchId() != null) {
										//Refreshing worklist data
										var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
										if (workListView != undefined) {
											var workListController = workListView.getController();
											if (workListController.getStore('workListDetails').getCount() > 0) {
												var wlIndex = workListController.getStore('workListDetails').findExact('batchId', Helper.getBatchId());
												if (wlIndex >= 0) {
													workListController.onRefreshBtnClick();
												}
											}
										}
									}
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	onAgentNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('nfAgentNumber').setValue('');
			me.lookupReference('nfAgentId').setValue('');
		}
	},
	onFindAgentBtnClick : function(btn) {
		// To Open the Agent search window and populate vendor list
		var me = this;
		me.fetchAgentList();
	},

	onAgentNumberEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchAgentList();
		}
	},
	fetchAgentList : function() {
		// To Open the agent search window
		var me = this;
		var agentSearchWindow = Ext.create('CapsPay.view.mainview.project.projectemployee.AgentSearchWindow');
		var agentSearchViewController = agentSearchWindow.getController();

		if (me.lookupReference('nfAgentNumber').getValue().trim() != '') {
			agentSearchViewController.lookupReference('txtAgentNumber').setValue(me.lookupReference('nfAgentNumber').getValue());

			var agentSearchStore = agentSearchViewController.getStore('agentSearchList');
			agentSearchStore.getProxy().setExtraParams({
				'param' : 'agentNumber',
				'paramValue' : me.lookupReference('nfAgentNumber').getValue().trim()
			});
			agentSearchStore.load(function(records, operation, success) {
				if (success) {
					if (agentSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Agents found for me criteria.', null, Ext.MessageBox.ERROR);
					} else if (agentSearchStore.getCount() == 1) {
						var selectedRecord = agentSearchStore.getAt(0);
						me.lookupReference('nfAgentNumber').setValue(selectedRecord.get('agentNumber'));
						me.lookupReference('nfAgentId').setValue(selectedRecord.get('agentId'));
						//eorEmployeeDataList.agentNum = me.lookupReference('nfAgentNumber').getValue();
						//eorEmployeeDataList.agentName = me.lookupReference('nfAgentName').getValue();
						// close the window'
						
						agentSearchWindow.destroy();
					}
				}
			});
		}
		// pass parent controller to pop up window
		agentSearchViewController.parentViewController = me;
	},

	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentProjectData();
		if (trackingKeyRecord != undefined) {

			if (trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('tk1Label').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1DefaultColumn').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Label').show();
				me.lookupReference('tk1Default').show();
				me.lookupReference('distantTk1Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk1DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk1DefaultColumn').setText(trackingKeyRecord.tk1Name);
				}
			} else {
				me.lookupReference('tk1Label').hide();
				me.lookupReference('tk1Default').hide();
				me.lookupReference('distantTk1Default').hide();
				me.lookupReference('tk1DefaultColumn').hide();
				me.lookupReference('distantTk1DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk2Allow == 1) {
				me.lookupReference('tk2Label').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2DefaultColumn').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Label').show();
				me.lookupReference('tk2Default').show();
				me.lookupReference('distantTk2Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk2DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk2DefaultColumn').setText(trackingKeyRecord.tk2Name);
				}
			} else {
				me.lookupReference('tk2Label').hide();
				me.lookupReference('tk2Default').hide();
				me.lookupReference('distantTk2Default').hide();
				me.lookupReference('tk2DefaultColumn').hide();
				me.lookupReference('distantTk2DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk3Allow == 1) {
				me.lookupReference('tk3Label').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3DefaultColumn').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Label').show();
				me.lookupReference('tk3Default').show();
				me.lookupReference('distantTk3Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk3DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk3DefaultColumn').setText(trackingKeyRecord.tk3Name);
				}
			} else {
				me.lookupReference('tk3Label').hide();
				me.lookupReference('tk3Default').hide();
				me.lookupReference('distantTk3Default').hide();
				me.lookupReference('tk3DefaultColumn').hide();
				me.lookupReference('distantTk3DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk4Allow == 1) {
				me.lookupReference('tk4Label').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4DefaultColumn').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Label').show();
				me.lookupReference('tk4Default').show();
				me.lookupReference('distantTk4Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk4DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk4DefaultColumn').setText(trackingKeyRecord.tk4Name);
				}
			} else {
				me.lookupReference('tk4Label').hide();
				me.lookupReference('tk4Default').hide();
				me.lookupReference('distantTk4Default').hide();
				me.lookupReference('tk4DefaultColumn').hide();
				me.lookupReference('distantTk4DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk5Allow == 1) {
				me.lookupReference('tk5Label').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5DefaultColumn').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Label').show();
				me.lookupReference('tk5Default').show();
				me.lookupReference('distantTk5Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk5DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk5DefaultColumn').setText(trackingKeyRecord.tk5Name);
				}
			} else {
				me.lookupReference('tk5Label').hide();
				me.lookupReference('tk5Default').hide();
				me.lookupReference('distantTk5Default').hide();
				me.lookupReference('tk5DefaultColumn').hide();
				me.lookupReference('distantTk5DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk6Allow == 1) {
				me.lookupReference('tk6Label').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6DefaultColumn').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6Label').show();
				me.lookupReference('tk6Default').show();
				me.lookupReference('distantTk6Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk6DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk6DefaultColumn').setText(trackingKeyRecord.tk6Name);
				}
			} else {
				me.lookupReference('tk6Label').hide();
				me.lookupReference('tk6Default').hide();
				me.lookupReference('distantTk6Default').hide();
				me.lookupReference('tk6DefaultColumn').hide();
				me.lookupReference('distantTk6DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk7Allow == 1) {
				me.lookupReference('tk7Label').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7DefaultColumn').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7Label').show();
				me.lookupReference('tk7Default').show();
				me.lookupReference('distantTk7Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk7DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk7DefaultColumn').setText(trackingKeyRecord.tk7Name);
				}
			} else {
				me.lookupReference('tk7Label').hide();
				me.lookupReference('tk7Default').hide();
				me.lookupReference('distantTk7Default').hide();
				me.lookupReference('tk7DefaultColumn').hide();
				me.lookupReference('distantTk7DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk8Allow == 1) {
				me.lookupReference('tk8Label').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8DefaultColumn').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8Label').show();
				me.lookupReference('tk8Default').show();
				me.lookupReference('distantTk8Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk8DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk8DefaultColumn').setText(trackingKeyRecord.tk8Name);
				}
			} else {
				me.lookupReference('tk8Label').hide();
				me.lookupReference('tk8Default').hide();
				me.lookupReference('distantTk8Default').hide();
				me.lookupReference('tk8DefaultColumn').hide();
				me.lookupReference('distantTk8DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk9Allow == 1) {
				me.lookupReference('tk9Label').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9DefaultColumn').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9Label').show();
				me.lookupReference('tk9Default').show();
				me.lookupReference('distantTk9Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk9DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk9DefaultColumn').setText(trackingKeyRecord.tk9Name);
				}
			} else {
				me.lookupReference('tk9Label').hide();
				me.lookupReference('tk9Default').hide();
				me.lookupReference('distantTk9Default').hide();
				me.lookupReference('tk9DefaultColumn').hide();
				me.lookupReference('distantTk9DefaultColumn').hide();
			}

			if (trackingKeyRecord.tk10Allow == 1) {
				me.lookupReference('tk10Label').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10DefaultColumn').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10Label').show();
				me.lookupReference('tk10Default').show();
				me.lookupReference('distantTk10Default').show();
				if ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk10DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk10DefaultColumn').setText(trackingKeyRecord.tk10Name);
				}
			} else {
				me.lookupReference('tk10Label').hide();
				me.lookupReference('tk10Default').hide();
				me.lookupReference('distantTk10Default').hide();
				me.lookupReference('tk10DefaultColumn').hide();
				me.lookupReference('distantTk10DefaultColumn').hide();
			}
		}
	},
	
	onProjectGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			var count = me.lookupReference('projectEmployeeGrid').getSelection().length;
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			var dltBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
			count > 1 ? saveBtn.disable() : saveBtn.enable();
			count > 1 ? dltBtn.disable() : dltBtn.enable();
		}
	},
	onShowAllEmployeesBtnClick : function(checkbox, newValue, oldValue) {
		var me = this;
		var store = me.getStore('projectEmployeesList');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isShowAllEmployees' : newValue ? 1 : 0
			});
			store.load();
		}
	}

});
