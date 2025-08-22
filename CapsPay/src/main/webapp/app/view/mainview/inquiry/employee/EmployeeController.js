/**
 * view controller of Employee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employee.EmployeeController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-employee-viewctrl',
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch'],
	
	onEmployeeRender : function() {
		var me = this;
		me.lookupReference('txtSSN').focus(false, 10);
	},

	onWorkStartDateChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		me.enableDateField(field, 'workStartDateFrom', 'workStartDateTo');
	},

	onCheckDateChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		me.enableDateField(field, 'checkDateFrom', 'checkDateTo');
	},

	enableDateField : function(field, fromRef, toRef) {
		var me = this;
		if (!field.getValue()) {
			me.lookupReference(fromRef).setValue(new Date());
			me.lookupReference(toRef).setValue(new Date());
		} else {
			me.lookupReference(fromRef).setValue('');
			me.lookupReference(toRef).setValue('');
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('employeeSearchForm').reset();
		me.clearCombo();
		me.clearGrid();
	},
	clearGrid : function() {
		var me = this;
		me.getStore('employeeList').removeAll();
		me.lookupReference('totalUnits').setValue(0.00);
		me.lookupReference('totalPensionUnits').setValue(0.00);
		me.lookupReference('totalAmount').setValue(0.00);
		me.lookupReference('totalPaid').setValue(0.00);
		var pagingToolbar = Ext.ComponentQuery.query('pagingtoolbar', me.getView())[0];
		me.getStore('employeeList').totalCount = me.getStore('employeeList').count(); // update the totalCount property of Store
		pagingToolbar.onLoad();
		pagingToolbar.updateInfo();
	},
	clearCombo : function() {
		var me = this;
		me.getStore('clientComboList').removeAll();
		me.getStore('projectComboList').removeAll();
		me.getStore('batchComboList').removeAll();
		me.getStore('unionComboList').removeAll();
		me.getStore('performanceTypeCmb').removeAll();
		me.getStore('payTypeCmb').removeAll();
	},
	
	// Drill down functionality
	onRowDoubleClick : function() {
		var me = this;
		// To Open timecard Detail window
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		var selectedRecord = me.lookupReference('employeeGrid').getSelectionModel().getSelection()[0].data;
		var drillId = currentForm.drillId;
		var batchNumber = selectedRecord.batchId;
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		if (drillId == '1') {
			// Load target batch work batch
			headerBatchCombo.setValue(batchNumber);
			headerBatchCombo.setRawValue(batchNumber);
			localStorage.setItem('batchId', batchNumber);
			Helper.removeDependentTabItem('isBatchHeaderDependent');
			Helper.setBatchId(batchNumber);
			var field = headerBatchCombo;
			headerController.loadClientAndProject(field);
		} else if (drillId == '2') {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('inquiry-employeecheck', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("Employee Check", "Employee Check", "table-icon", 'inquiry-employeecheck', me, false, ssn);
				// var employeeInquiry = Ext.create('CapsPay.view.mainview.inquiry.employee.Employee');
				var employeeInquiryView = Ext.ComponentQuery.query('inquiry-employeecheck')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		} else if (drillId == '3') {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('inquiry-payrollhistory', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("Payroll History", "Payroll History", "table-icon", 'inquiry-payrollhistory', me, false, ssn);
				// var employeeInquiry = Ext.create('CapsPay.view.mainview.inquiry.employee.Employee');
				var employeeInquiryView = Ext.ComponentQuery.query('inquiry-payrollhistory')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		} else {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false, ssn);
				var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		}
	},

	onSearchBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		currentForm.ssn = currentForm.ssn;
		var eorEmployeeId = currentForm.eorEmployeeId;
		var batchId = currentForm.batchId;
		var checkNumber = currentForm.checkNumber;
		if ((eorEmployeeId == null || eorEmployeeId == undefined) && (batchId == null || batchId == undefined) && (checkNumber == null || checkNumber == undefined)) {
			Helper.showMessage("Error", "You must enter either an SSN or a check number or a batch number.", Ext.MessageBox.ERROR);
		} else {
			me.getStore('employeeList').currentPage = 1;
			me.getEmployeeDetails();
			/*if (currentForm.clientId == null || currentForm.clientId == '') {
				me.getClientList(eorEmployeeId);
			}*/
		}
	},

	onCSVBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		var paymentStatus = 1;
		var consolidatedBy = 0;
		if (me.lookupReference('employeeGrid').getStore().data.length > 0) {
			
			if (currentForm.paymentStatus == 'Both') {
				paymentStatus = 1;
			} else if (currentForm.paymentStatus == 'Paid') {
				paymentStatus = 2;
			} else {
				paymentStatus = 3;
			}

			if (currentForm.consolidateBy == 'N') {
				consolidatedBy = 0;
			} else if (currentForm.consolidateBy == 'B') {
				consolidatedBy = 1;
			} else {
				consolidatedBy = 2;
			}
			
			var paramsObject = {
					eorEmployeeId : me.lookupReference('txtEorEmployeeId').getValue(),
					clientId : currentForm.clientId,
					projectId : currentForm.projectId,
					unionLocalId : currentForm.unionLocalId,
					occupationCode : currentForm.occupationCode,
					payType : currentForm.payTypeId,
					batchId : currentForm.batchId,
					voucherNumber : currentForm.voucherNumber == undefined ? '' : currentForm.voucherNumber,
					checkNumber : currentForm.checkNumber,
					isAllWorkDates : currentForm.isAllWorkDates,
					workStartDateFrom : currentForm.workStartDateFrom == undefined ? '' : currentForm.workStartDateFrom,
					workStartDateTo : currentForm.workStartDateTo == undefined ? '' : currentForm.workStartDateTo,
					isAllCheckDates : currentForm.isAllCheckDates,
					checkDateFrom : currentForm.checkDateFrom == undefined ? '' : currentForm.checkDateFrom,
					checkDateTo : currentForm.checkDateTo == undefined ? '' : currentForm.checkDateTo,
					consolidatedBy : consolidatedBy,
					paymentStatus : paymentStatus,
					startIndex : 0,
					sortColumn : 'checkDate',
					sortOrder : 'ASC', 
					batchType : currentForm.batchType,
					taxable : currentForm.taxable == undefined ? '' : currentForm.taxable, // change
					workedHours : currentForm.workedHours == undefined ? '' : currentForm.workedHours, // change
					pageSize : 10000 // change
					 
			};
			me.sendAjaxRequestforEmployeeInquiryCsv('submitReportController/getEmployeeInquiryForCsv', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforEmployeeInquiryCsv : function(serviceUrl, paramsObject) {		
		window.open(serviceUrl + "?eorEmployeeId=" + paramsObject.eorEmployeeId + "&clientId=" + paramsObject.clientId + "&projectId=" + paramsObject.projectId + "&unionLocalId=" 
				+ paramsObject.unionLocalId + "&occupationCode=" + paramsObject.occupationCode + "&payType=" + paramsObject.payType + "&batchId=" + paramsObject.batchId + "&voucherNumber=" 
				+ paramsObject.voucherNumber + "&checkNumber=" + paramsObject.checkNumber + "&isAllWorkDates=" + paramsObject.isAllWorkDates + "&workStartDateFrom=" + paramsObject.workStartDateFrom + "&workStartDateTo=" 
				+ paramsObject.workStartDateTo + "&isAllCheckDates=" + paramsObject.isAllCheckDates + "&checkDateFrom=" + paramsObject.checkDateFrom + "&checkDateTo=" + paramsObject.checkDateTo + "&consolidatedBy=" 
				+ paramsObject.consolidatedBy + "&paymentStatus=" + paramsObject.paymentStatus + "&startIndex=" + 0 +
				"&sortColumn=" + paramsObject.sortColumn + "&sortOrder=" + paramsObject.sortOrder + "&pageSize=" + 10000 + "&batchType=" + paramsObject.batchType + "&taxable="+ paramsObject.taxable+"&workedHours="+ paramsObject.workedHours, "_blank"); // change hardcoded values
		return;		
	},

	onSelectConsolidateBy : function(combo, record) {
		var me = this;
		if (combo.getValue() == 'C') {
			me.lookupReference('paidPaymentRadioBtn').setValue(true);
		} else {
			me.lookupReference('bothPaymentRadioBtn').setValue(true);
		}
		/*me.getEmployeeDetails();*/
	},

	validateEmployee : function() {
		var me = this;
		var checkNum = me.lookupReference('checkNum').getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();

		if (searchType == "SSN" && checkNum == "") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "").replace(/_/g, "");
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must enter either an SSN or a check number or a batch number.", null, Ext.MessageBox.ERROR);
				return false;
			}
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if (searchType == "SSN4LastName" && checkNum == "") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must enter either an SSN or a check number or a batch number.", null, Ext.MessageBox.ERROR);
				return false;
			}
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if ((searchType == "Phone" || searchType == "Corp" || searchType == "CorpFedId") && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value == null || param1Value == "")) {
				Helper.showMessage('Error', "You must enter either an SSN or a check number or a batch number.", null, Ext.MessageBox.ERROR);
				return false;
			}
		} else if (searchType == "Names" && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value.trim() == "")) {
				Helper.showMessage('Error', "You must enter either an SSN or a check number or a batch number.", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},

	onEnterKeyPressedVoucher : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getEmployeeDetails();
		}
	},

	onEnterKeyPressedCheck : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			if (field.value.length > 0) {
				me.getEmployeeDetails();
			}
		}
	},

	getEmployeeDetails : function() {
		var me = this;
		var employeeInquiryListStore = me.getStore('employeeList');
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		var paymentStatus = 1;
		var consolidatedBy = 0;

		if (currentForm.paymentStatus == 'Both') {
			paymentStatus = 1;
		} else if (currentForm.paymentStatus == 'Paid') {
			paymentStatus = 2;
		} else {
			paymentStatus = 3;
		}

		if (currentForm.consolidateBy == 'N') {
			consolidatedBy = 0;
		} else if (currentForm.consolidateBy == 'B') {
			consolidatedBy = 1;
		} else {
			consolidatedBy = 2;
		}
		var batchTypevar =  currentForm.batchType;
		var batchType = '';
		if (batchTypevar.length > 1) {
			for (var i = 0; i < batchTypevar.length; i++ ) {
				batchType = batchType +( i == 0 ? batchTypevar[i] : ',' + batchTypevar[i]);
			}
			
		}else {
		batchType = batchTypevar;
		}
		if (me.lookupReference('txtEorEmployeeId').getValue() > 0) {
			employeeInquiryListStore.getProxy().setExtraParams({
				'eorEmployeeId' : me.lookupReference('txtEorEmployeeId').getValue(), // currentForm.ssn,
				'clientId' : currentForm.clientId,
				'projectId' : currentForm.projectId,
				'unionLocalId' : currentForm.unionLocalId,
				'occupationCode' : currentForm.occupationCode,
				'payType' : currentForm.payTypeId,
				'batchId' : currentForm.batchId,
				'voucherNumber' : currentForm.voucherNumber,
				'checkNumber' : currentForm.checkNumber,
				'isAllWorkDates' : currentForm.isAllWorkDates,
				'workStartDateFrom' : currentForm.workStartDateFrom,
				'workStartDateTo' : currentForm.workStartDateTo,
				'isAllCheckDates' : currentForm.isAllCheckDates,
				'checkDateFrom' : currentForm.checkDateFrom,
				'checkDateTo' : currentForm.checkDateTo,
				'consolidatedBy' : consolidatedBy,
				'paymentStatus' : paymentStatus,
				'batchType' : batchType,
				'taxable' : currentForm.taxable == undefined ? '' : currentForm.taxable, // change
				'workedHours' : currentForm.workedHours == undefined ? '' : currentForm.workedHours // change
		//		'batchType' : currentForm.batchType
			});
			employeeInquiryListStore.load(function(records, operation, success) {
				if (success) {
					var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					Ext.MessageBox.hide();
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('totalUnits').setValue(result.totalsData.payUnits);
					me.lookupReference('totalPensionUnits').setValue(result.totalsData.pensionHours);
					me.lookupReference('totalAmount').setValue(result.totalsData.payAmount);
					me.lookupReference('totalPaid').setValue(result.totalsData.paidAmount);
			
				}
			});
		} else {
			Helper.showMessage('Error', "You must select an SSN", null, Ext.MessageBox.ERROR);
		}
	},

	getClientList : function(eorEmployeeId) {
		var me = this;
		var employeeClientListStore = me.getStore('clientComboList');
		employeeClientListStore.getProxy().setExtraParams({
			'eorEmployeeId' : eorEmployeeId
		});
		employeeClientListStore.load();
	},

	onClientSelect : function() {
		var me = this;
		me.clearStoreData(true, true, true);
		var employeeProjectListStore = me.getStore('projectComboList');
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		if (currentForm.clientId != null && currentForm.clientId != "") {
			employeeProjectListStore.getProxy().setExtraParams({
				'eorEmployeeId' : currentForm.eorEmployeeId,
				'clientId' : currentForm.clientId
			});
			employeeProjectListStore.load();
			me.getUnionLocalComboList();
		}
	},

	onClientBlur : function() {
		var me = this;
		var clientCombo = me.lookupReference('clientCmb');
		if (clientCombo.getRawValue() == "") {
			me.clearStoreData(true, true, true);
		}
	},

	clearStoreData : function(isProjectClear, isBatchClear, isUnionClear) {
		var me = this;
		if (isProjectClear) {
			me.getStore('projectComboList').removeAll();
			me.lookupReference('projectCmb').setValue('');
		}
		if (isBatchClear) {
			me.getStore('batchComboList').removeAll();
			me.lookupReference('batchCmb').setValue('');
		}
		if (isUnionClear) {
			me.getStore('unionComboList').removeAll();
			me.lookupReference('unionCmb').setValue('');
		}
	},

	onProjectSelect : function() {
		var me = this;
		me.clearStoreData(false, true, true);
		var employeeBatchListStore = me.getStore('batchComboList');
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		if (currentForm.projectId != null && currentForm.projectId != "") {
			employeeBatchListStore.getProxy().setExtraParams({
				'eorEmployeeId' : currentForm.eorEmployeeId,
				'clientId' : currentForm.clientId,
				'projectId' : currentForm.projectId
			});
			employeeBatchListStore.load();
			me.getUnionLocalComboList();
		}
	},
	
	onProjectBlur : function() {
		var me = this;
		var projectCombo = me.lookupReference('projectCmb');
		if (projectCombo.getRawValue() == "") {
			me.clearStoreData(false, true, true);
		}
	},

	getBatchList : function() {
		var me = this;
		var employeeBatchListStore = me.getStore('batchComboList');
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		employeeBatchListStore.getProxy().setExtraParams({
			'eorEmployeeId' : currentForm.eorEmployeeId,
			'clientId' : currentForm.clientId,
			'projectId' : currentForm.projectId
		});
		employeeBatchListStore.load();
	},

	onBatchSelect : function() {
		var me = this;
		/*me.getEmployeeDetails();*/
	},

	getUnionLocalComboList : function() {
		var me = this;
		var unionLocalComboStore = me.getStore('unionComboList');
		var contarctType = '';
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		if (me.lookupReference('projectCmb').getSelectedRecord() != undefined) {
			contarctType = me.lookupReference('projectCmb').getSelectedRecord().get('contractType');
		}
		unionLocalComboStore.getProxy().setExtraParams({
			'eorEmployeeId' : currentForm.eorEmployeeId,
			'contractType' : contarctType
		});
		unionLocalComboStore.load();
	},

	getPerformanceTypeComboList : function() {
		var me = this;
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		var performanceTypeComboStore = me.getStore('performanceTypeCmb');
		performanceTypeComboStore.getProxy().setExtraParams({
			'eorEmployeeId' : currentForm.eorEmployeeId
		});
		performanceTypeComboStore.load();
	},

	getPayTypeComboList : function() {
		var me = this;
		var currentForm = me.lookupReference('employeeSearchForm').getValues();
		var payTypeComboStore = me.getStore('payTypeCmb');
		payTypeComboStore.getProxy().setExtraParams({
			'eorEmployeeId' : currentForm.eorEmployeeId,
			'description' : ''
		});
		payTypeComboStore.load();
	},
	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSearch = cmb.getValue();
		if (empSearch == 'SSN') {
			me.lookupReference('txtSSN').show();
			me.lookupReference('txtEmployee').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtSSN').reset();
		} else if (empSearch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID' || empSearch == 'clientEmployeeAlternateID') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
		}
		if(empSearch == 'clientEmployeeAlternateID' && (Helper.getClientId() == null || Helper.getClientId() == '' || Helper.getClientId() == undefined || Helper.getClientId() == 0)) {
			Helper.showMessage('Info', "Please select a client on the header to search by Alternate ID.", null, Ext.MessageBox.INFO);
			return false;
		}
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	loadEorEmployeeList : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clientId = Helper.getClientId();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : '',
			'clientId' : clientId
		};
		if (employeeSearchCombo.getRawValue().trim().length < 0) {
			Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
			return false;
		}
		if(searchType == 'clientEmployeeAlternateID') {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			if(clientEmployeeAlternateID == null || clientEmployeeAlternateID.trim() == '') {
				Helper.showMessage('Info', "A valid Alternate ID is required.", null, Ext.MessageBox.INFO);
				return false;
			}
		}
		if(searchType == 'clientEmployeeAlternateID' && (Helper.getClientId() == null || Helper.getClientId() == '' || Helper.getClientId() == undefined || Helper.getClientId() == 0)) {
			Helper.showMessage('Info', "Please select a client on the header to search by Alternate ID.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = ssn;
			me.getEorEmployeeList(params);

		} else if (searchType == "ETCEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		}else if (searchType == "clientEmployeeAlternateID") {
				var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
				params.searchBy = clientEmployeeAlternateID;
				me.getEorEmployeeList(params);
		}  else if (searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			var lastName = me.lookupReference('txtEmployee1').getValue();
			lastName = lastName.replace(/'/g, "''");
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = ssn + '' + lastName;
			me.getEorEmployeeList(params);// ssn n lastname
		} else if (searchType == "Phone") {
			var phone = me.lookupReference('txtEmployee').getValue();
			params.searchBy = phone;
			me.getEorEmployeeList(params);
		} else if (searchType == "Corp") {
			var corporation = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporation;
			me.getEorEmployeeList(params);
		} else if (searchType == "CorpFedId") {
			var corporationFedId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporationFedId;
			me.getEorEmployeeList(params);
		} else {
			var lastName = me.lookupReference('txtEmployee').getValue();
			var firstName = me.lookupReference('txtEmployee1').getValue();
			lastName = lastName.replace(/'/g, "''");
			firstName = firstName.replace(/'/g, "''");
			params.searchBy = lastName + '#' + firstName;
			me.getEorEmployeeList(params);
		}
	},

	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchStore.getProxy().setExtraParams(params);
		eorEmployeeSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				me.clearGrid();
				me.clearCombo();
				var selectedRecord = eorEmployeeSearchStore.getAt(0);
				for(var i=0; i<eorEmployeeSearchStore.getCount(); i++) {
					if(eorEmployeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == null || eorEmployeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == 0) {
						var index = eorEmployeeSearchStore.findBy(function (record, id) {
							return record.get('eorEmployeeId') == eorEmployeeSearchStore.getAt(i).get('eorEmployeeId');
						});
						if (index >= 0) {
							eorEmployeeSearchStore.getAt(index).data.clientEmployeeAlternateID = '';
							eorEmployeeSearchStore.getAt(index).commit();
						}
					}
				}
				if (eorEmployeeSearchStore.getCount() == 0) {
					eorEmployeeSearchWindow.destroy();
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "AlternateEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this Alternate Employee ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "SSN4LastName") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Names") {
						Helper.showMessage('No Employee', 'No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Phone") {
						Helper.showMessage('No Employee', 'No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Corp") {
						Helper.showMessage('No Employee', 'No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "CorpFedId") {
						Helper.showMessage('No Employee', 'No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					}else if (searchType == "clientEmployeeAlternateID") {
						Helper.showMessage('No Employee', 'No Employee with Client Employee Alternate ID like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeSearchStore.getCount() == 1) {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						// close the window
						eorEmployeeSearchWindow.destroy();
						/*me.getEmployeeDetails();*/
						me.getClientList(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('clientCmb').clearValue();
						me.lookupReference('projectCmb').clearValue();
						me.lookupReference('batchCmb').clearValue();
						me.lookupReference('unionCmb').clearValue();
						me.lookupReference('perfCmb').clearValue();
						me.lookupReference('payTypeCmbd').clearValue();
						me.getPerformanceTypeComboList();
						me.getPayTypeComboList();
						me.lookupReference('txtSSN').selectText();
					}
				} else {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						if (params.searchType == "SSN4LastName") {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == "ETCEmployeeID" || params.searchType == "clientEmployeeAlternateID") {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						}
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		// pass parent controller to pop up window
		eorEmployeeSearchViewController.parentViewController = me;
	}

});
