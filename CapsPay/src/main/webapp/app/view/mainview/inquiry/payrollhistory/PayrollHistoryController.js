/**
 * Main's inquiry - Payroll History viewcontroller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.inquiry-payrollhistory-viewctrl',
	requires : ['CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin', 'CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo'],
	employeePayrollHistoryResult : null,
	w4InfoWindow : null,
	
	onPayrollHistoryRender : function() {
		var me = this;
		me.lookupReference('txtSSN').focus(false, 10);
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
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID'||empSearch == 'clientEmployeeAlternateID') {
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

	onClearBtnClick : function(btn) {
		var me = this;
		// reset the north region form
		me.lookupReference('northEmpSearchForm').reset();
		me.lookupReference('earningsForm').reset();
		me.lookupReference('federalForm').reset();
		me.lookupReference('stateTaxGrid').getStore().removeAll();
		me.lookupReference('localTaxGrid').getStore().removeAll();
		me.lookupReference('deductionGrid').getStore().removeAll();
        // CPY-3934: Clear Canada province grid
        me.lookupReference('canadaProvinceTaxGrid').getStore().removeAll();
	},
	onCheckInquiryBtnClick : function(btn) {

		var me = this;
		// Write code here for CheckInquiry
		// Open timecards screen if not opened on close
		var currentForm = me.lookupReference('northEmpSearchForm').getValues();
		var ssn = currentForm.ssn;
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		if (ssn) {
			// get the tabitem and remove it from tabpanel after eor change
			var employeeTab = Ext.ComponentQuery.query('inquiry-employeecheck', tabPanel)[0];
			if (employeeTab != undefined) {
				tabPanel.remove(employeeTab);
			}
			// Write code here for Employee Check
			Helper.showScreen("Employee Check", "Employee Check", "table-icon", 'inquiry-employeecheck', me, false, ssn);
			var employeeInquiryView = Ext.ComponentQuery.query('inquiry-employeecheck')[0];
			var employeeInquiryViewController = employeeInquiryView.getController();
			employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
			employeeInquiryViewController.loadEorEmployeeList();
		}
	},

	getPayrollHistory : function() {
		var me = this;
		var currentForm = me.lookupReference('northEmpSearchForm').getValues();
		var paramsObject = {
			eorEmployeeId : currentForm.eorEmployeeId,
			paySheetId : 0,
			checkNumber : currentForm.checkNumber,
			isAllCheckDates : currentForm.isAllCheckDates,
			checkDateFrom : currentForm.checkDateFrom,
			checkDateTo : currentForm.checkDateTo,
			taxYear : currentForm.yearId,
			quarter : currentForm.taxCalPeriod
		};
		me.sendAjaxRequest('submitReportController/getPayrollHistoryDetails', paramsObject);
	},

	sendAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					Ext.MessageBox.hide();
					me.employeePayrollHistoryResult = Ext.decode(response.responseText);
					var result = Ext.decode(response.responseText);
					me.w4InfoWindow = result.payrollHistoryW4Information;
					me.getStore('taxDeductionList').loadData(result.payrollHistoryDeductions);
					me.getStore('localTaxList').loadData(result.payrollHistoryLocal);
					var stateList = result.payrollHistoryState;
					for (var i = 0; i < stateList.length; i++) {
						if (stateList[i].sutaTaxableGross == 0 && stateList[i].sutaWh == 0 && stateList[i].stateTaxableGross == 0 && stateList[i].stateWh == 0 && stateList[i].stateSDIGross == 0 && stateList[i].stateSDIWh == 0) {
							stateList.splice(i, 1);
						}
					}
					me.getStore('stateTaxList').loadData(stateList);
                    // CPY-3934: Load Canada Province data
                    var canadaProvinceList = result.payrollHistoryCanadaProvince;
                    if (canadaProvinceList && canadaProvinceList.length > 0) {
                        // Remove empty entries
                        for (var i = 0; i < canadaProvinceList.length; i++) {
                            if (canadaProvinceList[i].provinceTaxableGross == 0 && canadaProvinceList[i].provinceWH == 0) {
                                canadaProvinceList.splice(i, 1);
                                i--;
                            }
                        }
                        me.getStore('canadaProvinceTaxList').loadData(canadaProvinceList);
                    } else {
                        me.getStore('canadaProvinceTaxList').removeAll();
                    }
					me.lookupReference('deductionsTotal').setValue(result.deductionsTotal ? result.deductionsTotal : 0.00);
					if (result.payrollHistoryEarnings != null) {
						me.lookupReference('wagesTotal').setValue(result.payrollHistoryEarnings.wagesTotal ? result.payrollHistoryEarnings.wagesTotal : 0.00);
					} else {
						me.lookupReference('wagesTotal').setValue('');
					}
					var wageTotal = me.lookupReference('wagesTotal').getValue();
					var deductionsTotal = me.lookupReference('deductionsTotal').getValue();
					var federalTaxTotal = result.payrollHistoryFedaral.totalFederal;
					var stateTaxTotal = result.stateTaxTotal ? result.stateTaxTotal : 0.00;
					var localTaxTotal = result.localTaxTotal ? result.localTaxTotal : 0.00;
                    // CPY-3934: Include Canada tax totals in net amount calculation
                    var canadaFederalTaxTotal = (result.payrollHistoryCanadaFederal && result.payrollHistoryCanadaFederal.totalCanadaFederal) ? result.payrollHistoryCanadaFederal.totalCanadaFederal : 0.00;
                    var canadaProvinceTaxTotal = result.canadaProvinceTaxTotal ? result.canadaProvinceTaxTotal : 0.00;
					var netAmount = wageTotal - (deductionsTotal + federalTaxTotal + stateTaxTotal + localTaxTotal + canadaFederalTaxTotal + canadaProvinceTaxTotal);
					var earningRecord = Ext.create('Ext.data.Model', {});
					Ext.apply(earningRecord.data, result.payrollHistoryEarnings);
					Ext.ComponentQuery.query('inquiry-payrollhistory-earnings')[0].loadRecord(earningRecord);
					if (result.payrollHistoryEarnings != null) {
						me.lookupReference('wagesTotal').setValue(result.payrollHistoryEarnings.wagesTotal ? result.payrollHistoryEarnings.wagesTotal : 0.00);
					} else {
						me.lookupReference('wagesTotal').setValue('');
					}
					me.lookupReference('netAmountfield').setValue(netAmount);
					var federalRecord = Ext.create('Ext.data.Model', {});
					Ext.apply(federalRecord.data, result.payrollHistoryFedaral);
					Ext.ComponentQuery.query('inquiry-payrollhistory-federal')[0].loadRecord(federalRecord);

                    // CPY-3934: Load Canada federal data
                    if (result.payrollHistoryCanadaFederal) {
                        var canadaFederalRecord = Ext.create('Ext.data.Model', {});
                        Ext.apply(canadaFederalRecord.data, result.payrollHistoryCanadaFederal);
                        Ext.ComponentQuery.query('inquiry-payrollhistory-federal')[0].loadRecord(canadaFederalRecord);
                    }

					var employerContributionRecord = Ext.create('Ext.data.Model', {});
					Ext.apply(employerContributionRecord.data, result.payrollHistoryEmployerContribution);
					Ext.ComponentQuery.query('inquiry-payrollhistory-earnings')[0].loadRecord(employerContributionRecord);
					if (result.payrollHistoryEmployerContribution != null) {
						me.lookupReference('ficaWHAmount').setValue(result.payrollHistoryEmployerContribution.ficaWHAmount ? result.payrollHistoryEmployerContribution.ficaWHAmount : 0.00);
						me.lookupReference('mediWHAmount').setValue(result.payrollHistoryEmployerContribution.mediWHAmount ? result.payrollHistoryEmployerContribution.mediWHAmount : 0.00);
					} else {
						me.lookupReference('ficaWHAmount').setValue('');
						me.lookupReference('mediWHAmount').setValue('');
					}
					if (result.payrollHistoryEarnings == null) {
						me.resetEarnings();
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
	
	resetEarnings : function() {
		var me = this;
		/*me.lookupReference('regularHours').setValue('0.00');
		me.lookupReference('regularWages').setValue('0.00');
		me.lookupReference('overtimeHours').setValue('0.00');
		me.lookupReference('overtimeWages').setValue('0.00');
		me.lookupReference('holidayHours').setValue('0.00');
		me.lookupReference('holidayWages').setValue('0.00');
		me.lookupReference('vacationHours').setValue('0.00');
		me.lookupReference('vacationWages').setValue('0.00');
		me.lookupReference('personalHours').setValue('0.00');
		me.lookupReference('personalWages').setValue('0.00');
		me.lookupReference('sickHours').setValue('0.00');
		me.lookupReference('sickWages').setValue('0.00');
		me.lookupReference('earningHours').setValue('0.00');
		me.lookupReference('earningWages').setValue('0.00');*/
		me.lookupReference('otherTaxableWages').setValue('0.00');
		me.lookupReference('otherNonTaxableWages').setValue('0.00');
	},

	onW4InfoBtnClick : function(btn) {
		// Write code here for w4 info
		var me = this;
		var w4Window = Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin');
		var w4Record = Ext.create('Ext.data.Model', {});
		Ext.apply(w4Record.data, me.employeePayrollHistoryResult.payrollHistoryW4Information[0]);
		w4Window.down('#w4InfoItemId').loadRecord(w4Record);
		w4Window.down('#nameItemId').setValue(me.lookupReference('dspCurrentEmployee').getValue());
	},
	onEFTInfoBtnClick : function(btn) {
		// Write code here for EFT info
		var me = this;
		var eFTWindow = Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo');
		eFTWindow.down('#eftDetailWinGridItemId').getStore().loadData(me.employeePayrollHistoryResult.payrollHistoryEftInformation);
		eFTWindow.down('#nameItemId').setValue(me.lookupReference('dspCurrentEmployee').getValue());
	},
	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getPayrollHistory();
		}
	},

	onDataSelect : function() {
		var me = this;
		if (!Ext.isEmpty(me.lookupReference('txtEorEmployeeId').getValue())) {
			me.getPayrollHistory();
		}
	},
	loadEorEmployeeList : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var clientId = Helper.getClientId();
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : '',
			'clientId' : clientId
		};
		if(searchType == 'clientEmployeeAlternateID' && (Helper.getClientId() == null || Helper.getClientId() == '' || Helper.getClientId() == undefined || Helper.getClientId() == 0)) {
			Helper.showMessage('Info', "Please select a client on the header to search by Alternate ID.", null, Ext.MessageBox.INFO);
			return false;
		}
		if(searchType == 'clientEmployeeAlternateID') {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			if(clientEmployeeAlternateID == null || clientEmployeeAlternateID.trim() == '') {
				Helper.showMessage('Info', "A valid Alternate ID is required.", null, Ext.MessageBox.INFO);
				return false;
			}
		}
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

		} else if (searchType == "ETCEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		} else if (searchType == "clientEmployeeAlternateID") {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = clientEmployeeAlternateID;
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
		var payrollEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var payrollEmployeeSearchViewController = payrollEmployeeSearchWindow.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		payrollEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			payrollEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		var eorEmployeeSearchStore = payrollEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchStore.getProxy().setExtraParams(params);
		eorEmployeeSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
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
					payrollEmployeeSearchWindow.destroy();
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "ETCEmployeeID") {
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
					} else if (searchType == "clientEmployeeAlternateID") {
						Helper.showMessage('No Employee', 'No Employee with this Client Employee Alternate ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeSearchStore.getCount() == 1) {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						payrollEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						payrollEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						me.getPayrollHistory();
						me.lookupReference('txtSSN').selectText();
					}
				} else {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						payrollEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						payrollEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						if (params.searchType == "SSN4LastName") {
							payrollEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							payrollEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == "ETCEmployeeID" || params.searchType == "clientEmployeeAlternateID" ) {
							payrollEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else {
							payrollEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							payrollEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						}
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		// pass parent controller to pop up window
		payrollEmployeeSearchViewController.parentViewController = me;
	}

});
