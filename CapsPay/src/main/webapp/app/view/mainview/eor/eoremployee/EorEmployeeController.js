/**
 * Main's eor - EorEmployee details view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-eoremployee-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [
			'CapsPay.view.mainview.eor.eoremployee.VendorSearchWin',
			'CapsPay.view.mainview.eor.eoremployee.AgentSearchWin',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorpState' ],
    eorEmployeeDataDetail : null,
	
    onEorEmployeeDataRender : function(field) {
		var me = this;
		me.lookupReference('txtSSN').focus(false,10);
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso' , 'US');
	},

	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSerch = cmb.getValue();
		if (empSerch == 'SSN') {
			me.lookupReference('txtSSN').show();
			me.lookupReference('txtEmployee').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtSSN').reset();
		} else if (empSerch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'EmployeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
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
		var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
		if(employeeSearchCombo.getRawValue().trim().length < 0) {
			Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
			return false;
		}
		if(searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{9}$/;
			if(!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return ;
			}
			params.searchBy = ssn;
			me.getEorEmployeeList(params);
			
		} else if(searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			var lastName = me.lookupReference('txtEmployee1').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if(!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return ;
			}
			params.searchBy = ssn +''+ lastName;
			me.getEorEmployeeList(params);//ssn n lastname
		} else if(searchType == "EmployeeId") {
			var employeeId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = employeeId;
			me.getEorEmployeeList(params);//emp id
		} else if(searchType == "Phone") {
			var phone = me.lookupReference('txtEmployee').getValue();
			params.searchBy = phone;
			me.getEorEmployeeList(params);
		} else if(searchType == "Corp") {
			var corporation = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporation;
			me.getEorEmployeeList(params);
		} else if(searchType == "CorpFedId") {
			var corporationFedId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporationFedId;
			me.getEorEmployeeList(params);
		} else {
			var lastName = me.lookupReference('txtEmployee').getValue();
			var firstName = me.lookupReference('txtEmployee1').getValue();
			params.searchBy = lastName + '#' + firstName;
			me.getEorEmployeeList(params);
		}
	},
	
	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
		Helper.showProgressWin('Loading...','Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		} 
		var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchStore.getProxy().setExtraParams(params);
		eorEmployeeSearchStore.load(function(records,operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if (eorEmployeeSearchStore.getCount() == 0) {
					eorEmployeeSearchWindow.destroy();
//					Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
					if (searchType == "EmployeeId") {
						Helper.showMessage('No Employee','No Employee with EmployeeId like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "SSN") {
						Helper.showMessage('No Employee','No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "SSN4LastName") {
						Helper.showMessage('No Employee','No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Names") {
						Helper.showMessage('No Employee','No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Phone") {
						Helper.showMessage('No Employee','No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Corp") {
						Helper.showMessage('No Employee','No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "CorpFedId") {
						Helper.showMessage('No Employee','No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					}
				} else if(eorEmployeeSearchStore.getCount() == 1) {
					var selectedRecord = eorEmployeeSearchStore.getAt(0);
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						var currentEmployee = selectedRecord.get('lastName') +', ' +selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
//						me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						// close the window
						eorEmployeeSearchWindow.destroy();
						me.loadEorEmployeeData(selectedRecord);
					}
				} else {
					if(params.searchType == "SSN4LastName") {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					} else if(params.searchType == "EmployeeId" || params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
					} else {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					}
				}
			}
			
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
    	// pass parent controller to pop up window
		eorEmployeeSearchViewController.parentViewController = me;
	},
	
	loadEorEmployeeData : function(selectedRecord) {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var eorEmployeeClientRehireStore = me.getStore('eorEmployeeClientRehireComboList');
		eorEmployeeClientRehireStore.getProxy().setExtraParams({
			'eorId' : eorId,
			'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
			'clientId' : 0
		});
		eorEmployeeClientRehireStore.load();
		var paramsObject = {
				eorId : eorId,
				eorEmployeeId : selectedRecord.get('eorEmployeeId')
		};
		me.sendAjaxRequest('eorEmployeeController/getEorEmployeeDataDetails', paramsObject);
	},
	
	sendAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 120000, //120 seconds
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					var eorEmployeeDataRecord = Ext.create('CapsPay.model.eor.EorEmployeeData',{});
					Ext.apply(eorEmployeeDataRecord.data, result[0]);
					me.lookupReference('eorEmployeeDataForm').loadRecord(eorEmployeeDataRecord);
				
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
	
	onClientRehireSelect : function() {
		var me = this;
		var clientRehire = me.lookupReference('clientRehireCombo').getSelectedRecord();
		if (clientRehire) {
			me.lookupReference('dfClientHireDate').setValue(clientRehire.get('clientHireDate'));
			me.lookupReference('dtRehireDate').setValue(clientRehire.get('rehireDate'));
		}
	},
	
	onCountryComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (cmbCountry) {
			stateStore.filter('iso' , cmbCountry);
		}
		
//		if(cmbCountry == 'US' || cmbCountry == 'CA') {
//			me.lookupReference('txtPhone1').addPlugin( new CapsPay.util.InputTextMask(
//			'999-999-9999'));
//			me.lookupReference('txtPhone2').addPlugin( new CapsPay.util.InputTextMask(
//			'999-999-9999'));
//			//me.lookupReference('txtPhone1').focus();
//			/*me.lookupReference('txtPhone1').updateLayout();
//			me.lookupReference('txtPhone1').updateLayout();*/
//		} else {
//			me.lookupReference('txtPhone1').addPlugin( new CapsPay.util.InputTextMask(
//			'9999999999'));
//			me.lookupReference('txtPhone2').addPlugin( new CapsPay.util.InputTextMask(
//			'9999999999'));
//			/*me.lookupReference('txtPhone1').updateLayout();*/
//			//me.lookupReference('txtPhone1').focus();
//		}
		
	},
	
	onCountryComboMailingSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('stateComboMailing').clearValue();
		var stateStore = me.getStore('stateComboMailingList');
		if (cmbCountry) {
			stateStore.filter('iso' , cmbCountry);
		}		
	},
	
	onFilingComboSelect : function(cmb, record, eOpts) {
		var me = this;
//		var cmbFiling = cmb.getValue();
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType').getValue();
		
		var nowDate = new Date();
		var past = new Date(birthDate);
	    var nowYear = nowDate.getFullYear();
	    var pastYear = past.getFullYear();
	    var age = nowYear - pastYear;
	    
	    var dayCount = 0;
	    
	    while(nowDate >= past) {
	    	dayCount++;
	    	past.setDate(past.getDate()+1);
	    }
	    
	    if(age <= 12 && dayCount < 4384) {
	    	if(cmb.getRawValue() == 'Married') {
	    		if((cmbEorDataEmployeeType != null) && (cmbEorDataEmployeeType != 'NRAXF') 
	    				&& (cmbEorDataEmployeeType != 'NRAXB') && (cmbEorDataEmployeeType != 'NRASV')
						  && (cmbEorDataEmployeeType != 'FOR'))
	    		Ext.Msg.alert('W4 Federal Data Error', 'Age is less than 12 so status must be single.');
	    		cmbFilingStatus.focus();
	    	}
	    }
	    else if(age <= 18 && dayCount < 6575) {
	    	if(cmb.getRawValue() == 'Married') {
	    		Ext.Msg.alert('Info', 'Maritial status is Married and employee age is less than 18, Please verify.');
	    		cmbFilingStatus.focus();
	    	}
	    }
	  
	},
	onSaveBtnClick : function() {
		var me = this;
		var currentForm = me.lookupReference('eorEmployeeDataForm').getValues();
		Ext.Ajax.request({
			url : 'eorEmployeeController/saveOrUpdateEorEmployeeData',
			timeout: 120000, //120 seconds
			method : 'POST',
			jsonData : currentForm,
			success : function(response) {
				try {
					
				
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
	
	isEorEmployeeDataValid : function(btn) {
		var me = this;
		var txtEmployeeSSN = me.lookupReference('txtEmployeeDataSSN');
		var cmbCitizen = me.lookupReference('cmbEmployeeCitizen');
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType');
		var cmbEmployeeStatus = me.lookupReference('cmbEmployeeStatus');
		var dtTermDate = me.lookupReference('dtTermDate');
		var cbPayToAgent = me.lookupReference('cbPayToAgent');
		var nfAgentNumber = me.lookupReference('nfAgentNumber');
		
		//W4 Federal State
		var nfAdditionalWh = me.lookupReference('nfAdditionalWh');
		var cbSuiResState = me.lookupReference('cbSuiResState');
		var cbFwtExempt = me.lookupReference('cbFwtExempt');
		var cbSpecifySuiState = me.lookupReference('cbSpecifySuiState');
		var rfLookIRSStatus = me.lookupReference('rfLookIRSStatus');
		var dtExemptExpiry = me.lookupReference('dtExemptExpiry');
		var cmbSuiState = me.lookupReference('cmbSuiState');
		
		//Check if ssn starts with 000 or 666 or 00 or 123-45-6789
		if((txtEmployeeSSN.getValue().substring(0,3) == '000') || (txtEmployeeSSN.getValue().substring(0,3) == '666')) {
			Ext.Msg.alert('Employee Data Error',
			'SSN should not contain 000/666 at 1-3 position');
			txtEmployeeSSN.focus(false,10);
		}
		else if(txtEmployeeSSN.getValue().substring(4,6) == '00') {
			Ext.Msg.alert('Employee Data Error',
			'SSN should not contain 00 at 4-5 position');
			txtEmployeeSSN.focus(false,10);
		}
		else if(txtEmployeeSSN.getValue().substring(7,11) == '0000') {
			Ext.Msg.alert('Employee Data Error',
			'SSN should not contain 0000 at 6-9 position');
			txtEmployeeSSN.focus(false,10);
		}
		else if(txtEmployeeSSN.getValue() == '123-45-6789') {
			Ext.Msg.alert('Employee Data Error',
			'Invalid SSN 123-45-6789');
			txtEmployeeSSN.focus(false,10);
		}
		
		//Check if Employee Status is 'Terminated' , must have a valid Term Date
		if((cmbEmployeeStatus.getValue() == "T") && (dtTermDate.getValue() == null)) {
			Ext.Msg.alert('Employee Data Error',
			'You must have a valid Term Date if Employee Status is "Terminated".');
			dtTermDate.focus(false,10);
		}
		
		//Check if Employee Types for a Citizen or Green Card are "W2" or "Corp".
		if(((cmbCitizen.getValue() == 'C') || (cmbCitizen.getValue() == 'G'))
				  &&(cmbEorDataEmployeeType.getValue() != 'W2')
				  &&(cmbEorDataEmployeeType.getValue() != 'CORP')) {
			Ext.Msg.alert('Employee Data Error',
				'The only valid Employee Types for a Citizen or Green Card are "W2" or "Corp".');
			cmbEorDataEmployeeType.focus(false,10);
		}
		//Check if Employee Types for a Non-Res Alien start with "NRA..."
		if((cmbCitizen.getValue() == 'A')
				  &&(!cmbEorDataEmployeeType.getRawValue().startsWith("NRA"))) {
			Ext.Msg.alert('Employee Data Error',
				'The only valid Employee Types for a Non-Res Alien start with "NRA...".');
			cmbEorDataEmployeeType.focus(false,10);
		}
		
		if((cmbCitizen.getValue() == 'N')
				  &&(cmbEorDataEmployeeType.getValue() != 'CORP')
				  &&(cmbEorDataEmployeeType.getValue() != 'FOR')) {
			Ext.Msg.alert('Employee Data Error',
				'The only valid Employee Types for a Non-Citizen is "Corp" or "Foreigner".');
			cmbEorDataEmployeeType.focus(false,10);
		}
		
		//Check if Pay to Agent is selected so there must be a valid Agent Number.
		if(cbPayToAgent.getValue()) {
			if(nfAgentNumber.getValue() == null) {
				Ext.Msg.alert('Employee Data Error',
				'Pay to Agent is selected so there must be a valid Agent Number.');
				nfAgentNumber.focus(false,10);
			}
		}
		
		//CHeck whether Specify Sui State checked or not
		if(cbSpecifySuiState.getValue() && cmbSuiState.getValue() == null) {
			Ext.Msg.alert('W4 Federal Data Error',
			'Sui State must be a valid state if Specify Sui State is checked.');
			cbSpecifySuiState.focus();
		}
		
		//Check 
		if(cbFwtExempt.getValue() && dtExemptExpiry.getValue() == null) {
			Ext.Msg.alert('W4 Federal Data Error',
			'Exempt Expiry must be a valid date if Is FWT Exempt is checked.');
			cmbSuiState.focus();
		}
		
	},
	
	
	
	
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm',
			msg :  'Are you sure you want to clear this data?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.lookupReference('eorEmployeeDataForm').reset();
					me.lookupReference('eorEmployeeI9Form').reset();
					me.lookupReference('eorEmployeeStateW4Form').reset();
					me.lookupReference('eorEmployeeGarnishmentsForm').reset();
					me.lookupReference('eorEmployeeDeductionsForm').reset();
					me.lookupReference('eorEmployeeDirectDepositForm').reset();
					
					if(me.lookupReference('eorEmployeeCorporation') != undefined) {
						me.lookupReference('eorEmployeeCorporationForm').reset();
						me.lookupReference('eorEmployeeTabPanel')
						.remove(me.lookupReference('eorEmployeeCorporation'),true);
					}
					if (me.lookupReference('eorEmployeeTrustFund') != undefined){
						me.lookupReference('eorEmployeeTrustFundForm').reset();
						me.lookupReference('eorEmployeeTabPanel')
						.remove(me.lookupReference('eorEmployeeTrustFund'),true);
					}
					me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('eorEmployeeData'),true);
					me.lookupReference('txtSSN').focus();
					me.getStore('stateComboList').filter('iso' , 'US');
					me.getStore('stateComboMailingList').filter('iso' , 'US');
				} else {
					return;
				}
			}

		});
		
	},
	onFindVendorBtnClick : function(btn) {
		// open Vendor search window
		Ext.create('CapsPay.view.mainview.eor.eoremployee.VendorSearchWin');
	},

	onFindAgentBtnClick : function(btn) {
		// open Agent search window
		Ext.create('CapsPay.view.mainview.eor.eoremployee.AgentSearchWin');
	},

	// to display Trust Fund Tab based on birth date age less than 18
	onBirthDateSelect : function(cmb, record, eOpts) {
		
		var birthDate = this.lookupReference('dtEmployeeBirthDate').getValue();
		
		var nowDate = new Date();
		var past = new Date(birthDate);
	    var nowYear = nowDate.getFullYear();
	    var pastYear = past.getFullYear();
	    var age = nowYear - pastYear;
	    
	    var dayCount = 0;
	    
	    while(nowDate >= past) {
	    	dayCount++;
	    	past.setDate(past.getDate()+1);
	    }
	    
	    if(age <= 18 && dayCount < 6575) {
	    	Ext.Msg.alert('Info', 'This person is a minor');
	    	if (this.lookupReference('eorEmployeeTrustFund') == undefined){
	    		if(this.lookupReference('eorEmployeeCorporation') == undefined) {
	    		this.lookupReference('eorEmployeeTabPanel')
				.insert(3,Ext.create('CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund',
					{
						title : 'Trust Fund',
						reference : 'eorEmployeeTrustFund'
					}));
	    		}
	    		else {
	    			this.lookupReference('eorEmployeeTabPanel')
					.insert(4,Ext.create('CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund',
						{
							title : 'Trust Fund',
							reference : 'eorEmployeeTrustFund'
						}));
	    		}
	    	}
	    }
	    else {
	    	if (this.lookupReference('eorEmployeeTrustFund') != undefined) {
				this.lookupReference('eorEmployeeTabPanel').remove(this.lookupReference('eorEmployeeTrustFund'),true);
			}
	    }
	},
	
	onEmployeeStatusComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var status = cmb.getValue();
		if (status == 'A' || status == 'T') {
			me.lookupReference('dtTermDate').enable();
		} else {
			me.lookupReference('dtTermDate').disable();
		}
	},
	
	// to display Corp tab when employee type is CORP
	onEmployeeTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var employeeType = record.get('employeeType');
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var nfNumAllowances = me.lookupReference('nfNumAllowances');
		var cbFwtExempt = me.lookupReference('cbFwtExempt');
		var dtExemptExpiry = me.lookupReference('dtExemptExpiry');
		
		cmbFilingStatus.enable();
//		nfNumAllowances.enable();
		cbFwtExempt.enable();
		dtExemptExpiry.enable();
		if (employeeType === 'CORP') {		//When Corp is selected
			me.lookupReference('eorEmployeeTabPanel').insert(3,Ext.create('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation',
						{
							title : 'Corp',
							reference : 'eorEmployeeCorporation'
						}));
			var fieldSet = me.lookupReference('fieldSetCorpState');
			for (var i = 0; i < 10; i++) {
				fieldSet.add({
					xtype : 'eor-eoremployee-corpstate'
				});
			}
			me.lookupReference('feldsetW4Federal').disable();
		} 
		else {
			if (me.lookupReference('eorEmployeeCorporation') != undefined) {
				me.lookupReference('eorEmployeeTabPanel').remove(me.lookupReference('eorEmployeeCorporation'),true);
			}
			me.lookupReference('feldsetW4Federal').enable();
			if (record.get('allowFedW4Override')) {
				if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
					if(!cmb.getRawValue().startsWith("NRA")) {
						cmbFilingStatus.enable();
					} else {
						cmbFilingStatus.setValue('4');
						cmbFilingStatus.disable();
					}
					nfNumAllowances.enable();
					if (record.get('employeeType') == 'W2') {
						cbFwtExempt.enable();
					} else {
						cbFwtExempt.disable();
					}
					dtExemptExpiry.enable();
				}
			} else {
				if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
					if(!cmb.getRawValue().startsWith("NRA")) {
						cmbFilingStatus.setValue('1');
					} else {
						cmbFilingStatus.setValue('4');
						nfNumAllowances.setValue('1');
					}
					cbFwtExempt.setValue(false);
					dtExemptExpiry.setValue(null);
				}
				cmbFilingStatus.disable();
				nfNumAllowances.disable();
				cbFwtExempt.disable();
				dtExemptExpiry.disable();
			}
			
			if (cmb.getRawValue().startsWith("NRA")) {
				me.lookupReference('dfNraExpiryDate').show();
			} else {
				me.lookupReference('dfNraExpiryDate').hide();
				me.lookupReference('dfNraExpiryDate').setValue(null);
			}
			
			
		}

	},
	
	onGarnishTypeComboSelect : function(cmb, record, eOpts) {

		var garnishType = cmb.getValue();
		if (garnishType == 'IRS_LEVY') {
			this.lookupReference('rfIRSLevy').show();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'CHILD_SUPPORT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').show();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'BANKRUPTCY') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').show();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'STATE') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').show();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'OTHER'
				|| garnishType == 'OTHER_IRS'
				|| garnishType == 'OTHER_STATE') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').show();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'CREDIT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').show();
			this.lookupReference('rfSpousalSupport').hide();
		} else if (garnishType == 'SPOUSAL_SUPPORT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').show();
		}
	},
	onStateW4ComboSelect : function(cmb,record,eopts){
		
	},
	renderEmployeeW4State: function(paramsList){
		var fieldSet=this.lookupReference('fieldSetStateW4Param');
		for(var i = 0; i< paramsList.length;i++){
			if(paramsList[i].listValues != null && paramsList[i].listValues != ''){
				fieldSet.add({
					xtype : 'combo',
					selectOnFocus : true,
					valueField:'id',
					displayField:'value',
					queryMode:'local',
					store :'',
					fieldLabel : ''
				},{
					xtype :'button',
					tooltip :'',
					tooltipType :'qtip'
				});
			}
			else if(paramsList[i].defaultValue == true ||  paramsList[i].defaultValue == false){
				fieldSet.add({
					xtype : 'radiogroup',
					fieldLabel:'',
					items:[]
					
				});
			}
			else{
				if(paramsList[i].description == 'Regular allowances'){
					fieldSet.add({
						xtype : 'textfield',
						fieldLabel:'',
						value :''
						
					},{
						xtype :'button',
						tooltip :'',
						tooltipType :'qtip'
					});
				}
			}
		}
	}

});
