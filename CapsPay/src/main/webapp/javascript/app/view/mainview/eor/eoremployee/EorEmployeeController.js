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
		this.lookupReference('txtEmployeeDataSSN').focus();
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		debugger;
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
					me.lookupReference('txtEmployeeDataSSN').focus();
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
		
		var birthDate = cmb.getValue();
		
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
		if (employeeType === 'CORP') {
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
		} else {
			if (this.lookupReference('eorEmployeeCorporation') != undefined) {
				this.lookupReference('eorEmployeeTabPanel')
						.remove(this.lookupReference('eorEmployeeCorporation'),true);
			}
		}

	},
	
	onEmpSearchComboSelect : function(cmb, record, eOpts) {

		var empSerch = cmb.getValue();

		if (empSerch == 'SSN') {
			this.lookupReference('ssnTxt').show();
			this.lookupReference('employeeTxt').hide();
			this.lookupReference('employeeTxt1').hide();
		} else if (empSerch == 'SSN4LastName') {
			this.lookupReference('ssnTxt').show();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').hide();
		} else if (empSerch == 'Names') {
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').show();
		} else if (empSerch == 'idEmployee'
				|| empSerch == 'Phone' || empSerch == 'Corp'
				|| empSerch == 'CorpFedId') {
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').hide();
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
					xtype:'combo',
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
