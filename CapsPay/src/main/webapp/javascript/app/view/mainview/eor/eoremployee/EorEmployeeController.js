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

	onEorEmployeeDataRender : function(field) {
		this.lookupReference('txtSSN').focus(false,10);
	},
	
	onCountryComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		
//		if(cmbCountry == 'US' || cmbCountry == 'CA') {
//			me.lookupReference('txtPhone1').addPlugin( new CapsPay.util.InputTextMask(
//			'999-999-9999'));
//			me.lookupReference('txtPhone2').addPlugin( new CapsPay.util.InputTextMask(
//			'999-999-9999'));
//			//me.lookupReference('txtPhone1').focus();
//			/*me.lookupReference('txtPhone1').updateLayout();
//			me.lookupReference('txtPhone1').updateLayout();*/
//		}
//		else {
//			me.lookupReference('txtPhone1').addPlugin( new CapsPay.util.InputTextMask(
//			'9999999999'));
//			me.lookupReference('txtPhone2').addPlugin( new CapsPay.util.InputTextMask(
//			'9999999999'));
//			/*me.lookupReference('txtPhone1').updateLayout();*/
//			//me.lookupReference('txtPhone1').focus();
//		}
		
	},
	
	onFilingComboSelect : function(cmb, record, eOpts) {
		var me = this;
		debugger;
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
	
	onSaveBtnClick : function(btn) {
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
			title : 'Confirm?',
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
				this.lookupReference('eorEmployeeTabPanel')
						.remove(this.lookupReference('eorEmployeeTrustFund'),true);
			}
	    }
	},
	
	// to display Corp tad when employee type is CORP
	onEmployeeTypeComboSelect : function(cmb, record, eOpts) {
		var employeeType = record.get('employeeType');
		var me = this;
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var nfNumAllowances = me.lookupReference('nfNumAllowances');
		var cbFwtExempt = me.lookupReference('cbFwtExempt');
		var dtExemptExpiry = me.lookupReference('dtExemptExpiry');
		
		cmbFilingStatus.enable();
//		nfNumAllowances.enable();
		cbFwtExempt.enable();
		dtExemptExpiry.enable();
		if (employeeType === 'CORP') {		//When Corp is selected
			this.lookupReference('eorEmployeeTabPanel')
					.insert(3,Ext.create('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation',
						{
							title : 'Corp',
							reference : 'eorEmployeeCorporation'
						}));
			var fieldSet = this.lookupReference('fieldSetCorpState');
			for (var i = 0; i < 10; i++) {
				fieldSet.add({
					xtype : 'eor-eoremployee-corpstate'
				});
			}
			me.lookupReference('feldsetW4Federal').disable();
		} 
		else {
			if (this.lookupReference('eorEmployeeCorporation') != undefined) {
				this.lookupReference('eorEmployeeTabPanel')
						.remove(this.lookupReference('eorEmployeeCorporation'),true);
			}
			me.lookupReference('feldsetW4Federal').enable();
			if(employeeType === 'W2') {
//				cmbFilingStatus.enable();
				nfNumAllowances.enable();
//				cbFwtExempt.enable();
//				dtExemptExpiry.enable();
			}
			else if(cmb.getRawValue().startsWith("NRA")) {
				cmbFilingStatus.disable();
				cmbFilingStatus.setValue('4');
				nfNumAllowances.disable();
				nfNumAllowances.setValue('1');
				cbFwtExempt.disable();
				dtExemptExpiry.disable();
			}
			else if(employeeType === 'FOR') {
				cmbFilingStatus.disable();
				cmbFilingStatus.setValue('1');
				nfNumAllowances.disable();
				nfNumAllowances.setValue('1');
				cbFwtExempt.disable();
				dtExemptExpiry.disable();
			}
		}

	},
	
	onEmpSearchComboSelect : function(cmb, record, eOpts) {

		var empSerch = cmb.getValue();
		if (empSerch == 'SSN') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').hide();
			this.lookupReference('txtEmployee1').hide();
		} else if (empSerch == 'SSN4LastName') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		} else if (empSerch == 'Names') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').show();
		} else if (empSerch == 'idEmployee'
				|| empSerch == 'Phone' || empSerch == 'Corp'
				|| empSerch == 'CorpFedId') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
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
