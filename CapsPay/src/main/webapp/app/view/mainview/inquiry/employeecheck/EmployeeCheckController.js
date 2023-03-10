/**
 * view controller of EmployeeCheck view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-employeecheck-viewctrl',
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch', 'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearch'],
	eorEmployeeId : null,

	onEmployeeCheckRender : function() {
		var me = this;
		me.lookupReference('txtSSN').focus(false, 10);
		if (!Permission.isUserAuthorized("IqEmployeeCheck_Stop_Payment",null)) {
			me.lookupReference('createStopPaymentBtn').hide();
		}
	},

	onCheckStubBtnClick : function(btn) {
		var me = this;
		var selectedCheck = me.lookupReference('employeeCheckGrid').getSelection()[0];
		if (selectedCheck != undefined) {
			Helper.showMessage("Info", "Check# " + selectedCheck.get('checkNumber') + " is generating. Please wait ", btn, Ext.MessageBox.INFO);
			var fileRefId = selectedCheck.get('fileRefId');
		    console.log('fileRefId:',fileRefId);
			if (fileRefId !=undefined && fileRefId != null){				
				var paramsObject = {
					checkNumber : selectedCheck.get('checkNumber'),
					sscn : selectedCheck.get('payeeSSN')
				};
				console.log('checknumber:',paramsObject.checkNumber);
				console.log('ssn:',paramsObject.sscn);
				me.sendAjaxRequestForCheckReportFromFMS('submitReportController/checkStubReportFromFMS', paramsObject);	
				console.log('Fetched report from S3 bucket');			
				} else {
				console.log('Generating report from CapsPay');	
				var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
				var clientId = selectedCheck.get('clientId');
				var projectId = selectedCheck.get('projectId');
				var paramsObject = {
					checkNumber : selectedCheck.get('checkNumber'),
					clientId : clientId,
					projectId : projectId,
					isCheckStub : 1,
					userId : Helper.getLoginUserId(),
					eorId : eorId,
					userName : Helper.getLoginData().userId,
					sscn : selectedCheck.get('payeeSSN')
				};
				me.sendAjaxRequestForReport('submitReportController/checkStubReport', paramsObject);
			}
		} else {
			Helper.showMessage("No Selection", "Please select a check in the list below", btn, Ext.MessageBox.INFO);
		}
	},

	sendAjaxRequestForReport : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.reportAuditId) {
						var param = {
							auditReportId : result.reportAuditId,
							userId : Helper.getLoginUserId()
							};
							me.sendAjaxRequestforDisplayReport('submitReportController/displaySubmitReport', param);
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

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},

	PostToTarget : function(data, target, url) {
		try {
			var pForm = $j('#formPost');
			pForm.remove();
			pForm = $j('<Form />').attr('id', 'formPost');
			$j('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $j('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);

			}

			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			console.log(err);
		}
	},
	sendAjaxRequestForCheckReportFromFMS : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			params : paramsObject,			
			success : function(response) {
				try {
					var fmsUrl = response.responseText
					console.log(response.responseText);
					me.sendAjaxRequestforDisplayFMSReport(fmsUrl);
					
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

	sendAjaxRequestforDisplayFMSReport : function(url) {
		window.open(url);
		return;
	},
	onCreateStopPaymentBtnClick : function() {
		var me = this;
		var selectedCheck = me.lookupReference('employeeCheckGrid').getSelection()[0];
		if (selectedCheck != undefined) {
			me.stopPaymentRequest(selectedCheck.get('checkNumber'), 'A');
		} else {
			Helper.showMessage('Error', "No Employee Check# is selected", null, Ext.MessageBox.INFO);
			me.lookupReference('createStopPaymentBtn').setDisabled(true);
		}
	},
	
	stopPaymentRequest : function(checkNumber, stopPaymentActionType) {
		var me = this;
		var paramsObject = {
			checkNumber : checkNumber,
			stopPaymentActionType : stopPaymentActionType,
			userId : Helper.getLoginUserId()
		};
		Ext.Ajax.request({
			url : 'employeeCheckController/stopPaymentRequest',
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			params : paramsObject,
			success : function(response) {
				try {
//					var result = Ext.decode(response.responseText);
					me.getEmployeeCheckList();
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
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			if (Ext.isEmpty(selectedRecord.get('stopDate'))) {
				me.lookupReference('createStopPaymentBtn').setDisabled(false);
			} else {
				me.lookupReference('createStopPaymentBtn').setDisabled(true);
			}
			if (selectedRecord.get('paymentType') == 'D' || !Ext.isEmpty(selectedRecord.get('postDate'))) {
				me.lookupReference('createStopPaymentBtn').setDisabled(true);
			}
		}
	},
	onCheckDateChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromCheckDate', 'toCheckDate');
	},
	enableDateField : function(field, fromRef, toRef) {
		if (!field.getValue()) {
			this.lookupReference(fromRef).setValue(new Date());
			this.lookupReference(toRef).setValue(new Date());
		} else {
			this.lookupReference(fromRef).setValue('');
			this.lookupReference(toRef).setValue('');
		}
	},
	openFormrDetails : function(view, record, item, index, e, eOpts) {
		var me = this;
		// To Open timecard Detail window
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var currentForm = me.lookupReference('empCheckForm').getValues();
		var selectedRecord = me.lookupReference('employeeCheckGrid').getSelectionModel().getSelection()[0].data;
		var drillId = currentForm.drillId;
		if (drillId == '1') {
			var batchNumber = selectedRecord.batchId;
			headerBatchCombo.setValue(batchNumber);
			localStorage.setItem('batchId', batchNumber);
			Helper.removeDependentTabItem('isBatchHeaderDependent');
			Helper.setBatchId(batchNumber);
			var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
			headerController.getBatchDetailByBatchNumber(batchNumber, eorId, 0);
		} else if (drillId == '2') {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('inquiry-employee', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("Employee", "Employee", "table-icon", 'inquiry-employee', me, false, ssn);
				var employeeInquiryView = Ext.ComponentQuery.query('inquiry-employee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.loadEorEmployeeList();

			}
		} else if (drillId == '3') {
			var ssn = currentForm.ssn;
			var checkNumber = selectedRecord.checkNumber;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('inquiry-payrollhistory', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("Payroll History", "Payroll History", "table-icon", 'inquiry-payrollhistory', me, false, ssn);
				var employeeInquiryView = Ext.ComponentQuery.query('inquiry-payrollhistory')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.lookupReference('checkNum').setValue(checkNumber);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		}

		else {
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
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('empCheckForm').reset();
		me.getStore('employeeCheckList').removeAll();
		me.lookupReference('paidAmmount').setValue(0.00);
		me.lookupReference('createStopPaymentBtn').setDisabled(true);
		// code to reset the paging toolbar
		var pagingToolbar = Ext.ComponentQuery.query('pagingtoolbar', me.getView())[0];
		me.getStore('employeeCheckList').totalCount = me.getStore('employeeCheckList').count(); // update the totalCount property of Store
		pagingToolbar.onLoad();
		pagingToolbar.updateInfo();
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getEmployeeCheckList();
		}
	},

	onDataSelect : function() {
		var me = this;
		me.getEmployeeCheckList();
	},
	onSearchBtnClick : function(btn) {

		var me = this;
		me.getStore('employeeCheckList').currentPage = 1;
		if (me.validateEmployee()) {
			me.getEmployeeCheckList();
		}
	},

	onCSVBtnClick : function() {
		var me = this;
		var currentForm = me.lookupReference('empCheckForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();

		if (me.lookupReference('employeeCheckGrid').getStore().data.length > 0) {
			var checkStatus = 0;
			var quarter = 0;
			if (currentForm.checks == 'allChecks') {
				checkStatus = 'A';
			} else if (currentForm.checks == 'activeChecks') {
				checkStatus = 'C';
			} else {
				checkStatus = 'V';
			}
			if (currentForm.taxCalPeriod == 5) {
				quarter = 5;
			} else if (currentForm.taxCalPeriod == 1) {
				quarter = 1;
			} else if (currentForm.taxCalPeriod == 2) {
				quarter = 2;
			} else if (currentForm.taxCalPeriod == 3) {
				quarter = 3;
			} else {
				quarter = 4;
			}
			var paramsObject = {
				eorId : eorId,
				eorEmployeeId : currentForm.eorEmployeeId,
				checkNumber : currentForm.checkNumber,
				searchState : currentForm.state ? currentForm.state : '',
				allCheckDates : currentForm.isCheckDate ? 1 : 0,
				checkDateFrom : currentForm.checkDateFrom ? currentForm.checkDateFrom : '',
				checkDateTo : currentForm.checkDateTo ? currentForm.checkDateTo : '',
				taxYear : currentForm.taxYear ? currentForm.taxYear : '',
				checkStatus : checkStatus == 0 ? 0 : checkStatus,
				quarter : quarter,
				sortColumn : 'checkDate',
				sortOrder : 'ASC'
			};
			me.sendAjaxRequestforEmployeeCheck('submitReportController/getEmployeeCheckListCsv', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},

	sendAjaxRequestforEmployeeCheck : function(serviceUrl, paramsObject) {
		window
				.open(serviceUrl + "?eorId=" + paramsObject.eorId + "&eorEmployeeId=" + paramsObject.eorEmployeeId + "&checkNumber=" + paramsObject.checkNumber + "&allCheckDates=" + paramsObject.allCheckDates + "&checkDateFrom=" + paramsObject.checkDateFrom + "&checkDateTo="
						+ paramsObject.checkDateTo + "&taxYear=" + paramsObject.taxYear + "&quarter=" + paramsObject.quarter + "&checkStatus=" + paramsObject.checkStatus + "&sortColumn=" + paramsObject.sortColumn + "&sortOrder=" + paramsObject.sortOrder + "&startIndex=" + 0 + "&pageSize=" + 10000,
						"_blank");
		return;
	},

	getEmployeeCheckList : function() {
		var me = this;
		var currentForm = me.lookupReference('empCheckForm').getValues();
		me.getStore('employeeCheckList').removeAll();
		me.lookupReference('createStopPaymentBtn').setDisabled(true);
		var employeeCheckListStore = me.getStore('employeeCheckList');
		var eorEmployeeId = currentForm.eorEmployeeId;
		var checkNumber = currentForm.checkNumber;
		if (eorEmployeeId > 0 || checkNumber > 0) {
			var checkStatus = 0;
			var quarter = 0;
			if (currentForm.checks == 'allChecks') {
				checkStatus = 'A';
			} else if (currentForm.checks == 'activeChecks') {
				checkStatus = 'C';
			} else {
				checkStatus = 'V';
			}
			if (currentForm.taxCalPeriod == 5) {
				quarter = 5;
			} else if (currentForm.taxCalPeriod == 1) {
				quarter = 1;
			} else if (currentForm.taxCalPeriod == 2) {
				quarter = 2;
			} else if (currentForm.taxCalPeriod == 3) {
				quarter = 3;
			} else {
				quarter = 4;
			}
			employeeCheckListStore.getProxy().setExtraParams({
				'eorEmployeeId' : currentForm.eorEmployeeId,
				'checkNumber' : currentForm.checkNumber,
				'searchState' : currentForm.state ? currentForm.state : null,
				'allCheckDates' : currentForm.isCheckDate ? 1 : 0,
				'checkDateFrom' : currentForm.checkDateFrom ? currentForm.checkDateFrom : null,
				'checkDateTo' : currentForm.checkDateTo ? currentForm.checkDateTo : null,
				'taxYear' : currentForm.taxYear ? currentForm.taxYear : null,
				'checkStatus' : checkStatus == 0 ? null : checkStatus,
				'quarter' : quarter
			});

			employeeCheckListStore.load(function(records, operation, success) {
				if (success) {
					var checkNum = me.lookupReference('checkNum').getValue();
					if(checkNum != null && records.length > 1 && currentForm.ssn == "") {
						var eorEmployeeCheckSearchWindow = Ext.create('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearch');
						var eorEmployeeCheckSearchViewController = eorEmployeeCheckSearchWindow.getController();
						eorEmployeeCheckSearchWindow.down('#employeeCheckDetailWinGridItemId').getStore().loadData(records);
						me.getStore('employeeCheckList').removeAll();
						eorEmployeeCheckSearchViewController.parentViewController = me;
					}
					var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					Ext.MessageBox.hide();
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('paidAmmount').setValue(result.totalsData.paid);
//					if (currentForm.checkNumber != '' && result.dataList.length > 0) {
//						me.lookupReference('txtSSN').setValue(result.dataList[0].payeeSSN);
//						me.lookupReference('dspCurrentEmployee').setValue(result.dataList[0].payeeName);
//						me.lookupReference('dspCurrentCorporation').setValue(result.dataList[0].payeeCorp);
//						me.lookupReference('txtEorEmployeeId').setValue(result.dataList[0].eorEmployeeId);
//					}
				}
			});
		} else {
			employeeCheckListStore.removeAll();
		}
	},

	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSearch = cmb.getValue();
		if (empSearch == 'SSN') {
			me.lookupReference('txtSSN').show();
			me.lookupReference('txtEmployee').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtSSN').reset();
		} else if (empSearch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'AlternateEmployeeID') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
		} else if (empSearch == 'ClientEmployeeID') {
			me.lookupReference('txtEmployee').show();
			me.lookupReference('customerNumCombo').show();
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('customerNumCombo').reset();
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
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var customerNumCombo = searchType == 'ClientEmployeeID' ? me.lookupReference('customerNumCombo') : "";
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

		} else if (searchType == "AlternateEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		} else if (searchType == "SSN4LastName") {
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
		} else if (searchType == "ClientEmployeeID") {
			var clientEmployeeID = me.lookupReference('txtEmployee').getValue();
			var clientId = customerNumCombo.getValue();
			if((clientId && clientEmployeeID) == null || (clientId && clientEmployeeID) == ""){
				Helper.showMessage('Invalid Search', "Search requires data in both fields.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = clientEmployeeID;
			params.clientId = clientId;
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
	validateEmployee : function() {
		var me = this;
		var checkNum = me.lookupReference('checkNum').getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();

		if (searchType == "SSN" && checkNum == "") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "").replace(/_/g, "");
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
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
				Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
				return false;
			}
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if ((searchType == "Phone" || searchType == "Corp" || searchType == "CorpFedId" || searchType == "AlternateEmployeeID") && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value == null || param1Value == "")) {
				Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
				return false;
			}
		} else if (searchType == "Names" && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value.trim() == "")) {
				Helper.showMessage('Error', "You must provide an SSN or a check number..", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},
	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeCheckSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeCheckSearchViewController = eorEmployeeCheckSearchWindow.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeCheckSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		var eorEmployeeCheckSearchStore = eorEmployeeCheckSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeCheckSearchStore.getProxy().setExtraParams(params);
		eorEmployeeCheckSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				var selectedRecord = eorEmployeeCheckSearchStore.getAt(0);
				if (eorEmployeeCheckSearchStore.getCount() == 0) {
					eorEmployeeCheckSearchWindow.destroy();
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "AlternateEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this ETC Employee ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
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
					} else if (searchType == "ClientEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with Alternate ID ' + me.lookupReference('txtEmployee').getValue() + ' and Customer Number Search ' + me.lookupReference('customerNumCombo').lastMutatedValue + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeCheckSearchStore.getCount() == 1) {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						me.getEmployeeCheckList();
						me.lookupReference('txtSSN').selectText();
					}
				} else {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						if (params.searchType == "SSN4LastName") {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == "AlternateEmployeeID") {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else if (params.searchType == "ClientEmployeeID") {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeCheckSearchViewController.lookupReference('customerNumCombo').setValue(me.lookupReference('customerNumCombo').getValue());
						} else {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						}
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		// pass parent controller to pop up window
		eorEmployeeCheckSearchViewController.parentViewController = me;
	},
	
	onEorEmployeeCustomerNumSelect : function(cmb, record, e) {
		var me = this;
		me.loadEorEmployeeList();
	},
	
	onCustomerNumSearch : function(field, e){
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
	    var customerNum = field.getValue();
		
		if(e.getKey() == e.ENTER && customerNum.length >= 4){
		var store = me.getStore('eorEmployeeCustomerNum');
		store.getProxy().setExtraParams({
			'eorId' : eorId,
			'customNum' : customerNum
		});
		store.load(function(records, opertaion, success){
			if(success) {
				field.expand();
			}
		});	
	  }
	}
});
