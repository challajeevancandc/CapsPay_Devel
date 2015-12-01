/**
 * This is Projects
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'client-projectsform',
	autoScroll : true,
	bodyPadding : 10,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 160,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Project Id',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'projectId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Project Name',
			width : '50%',
			maxWidth : 470,
			allowBlank : false,
			name : 'projectName'
    	}, {
    		xtype : 'customtextfield',
			fieldLabel : 'Job Number',
			labelWidth : 90,
			maxLength : 20,
			maxWidth : 170,
			width : '20%',
			margin : '0 0 0 10',
			name : 'jobNumber'
		} ]
	},
	{
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		maxWidth : 650,
		maxLength : 255,
		name : 'description'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'combo',
			fieldLabel : 'Project Type',
			width : '50%',
			maxWidth : 470,
			name : 'contractType'
    	}, {
    		xtype : 'checkbox',
			fieldLabel : 'Option To Waive MP',
			labelWidth : 120,
			maxWidth : 150,
			inputValue : 1,
			uncheckedValue : 0,
			width : '15%',
			margin : '0 0 0 10',
			name : 'isOptionToWaiveMP'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'CWFT Exempt',
			labelWidth : 100,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			width : '15%',
			margin : '0 0 0 20',
			name : 'isCFWTExempt'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'Sick Time Accrual',
			labelWidth : 110,
			inputValue : 1,
			uncheckedValue : 0,
			checked : true,
			maxWidth : 110,
			width : '15%',
			margin : '0 0 0 20',
			name : 'isSickTimeAccrual'
		} ]
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : '0 0 5 0',
		items : [{
			xtype : 'combo',
			fieldLabel : 'Project Location 1',
			width : '40%',
			maxWidth : 350,
			name : ''
    	}, {
    		xtype : 'numberfield',
			fieldLabel : 'Zip1',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 20,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'combo',
			fieldLabel : 'Project Location 2',
			labelWidth : 120,
			width : '30%',
			margin : '0 0 0 10',
			maxWidth : 320,
			name : ''
    	}, {
    		xtype : 'numberfield',
			fieldLabel : 'Zip2',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 20,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			name : ''
		} ]
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			fieldLabel : 'Project Location 3',
			width : '40%',
			maxWidth : 350,
			name : ''
    	}, {
    		xtype : 'numberfield',
			fieldLabel : 'Zip3',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 20,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'combo',
			fieldLabel : 'Project Location 4',
			labelWidth : 120,
			width : '30%',
			margin : '0 0 0 10',
			maxWidth : 320,
			name : ''
    	}, {
    		xtype : 'numberfield',
			fieldLabel : 'Zip4',
			hideTrigger : true,
			labelWidth : 40,
			maxLength : 20,
			maxWidth : 110,
			width : '20%',
			decimalPrecision : 0,
			margin : '0 0 0 10',
			name : ''
		} ]
	},
	{
		xtype : 'customtextfield',
		fieldLabel : 'Project Coordinator Name',
		allowBlank : false,
		maxWidth : 470,
		maxLength : 45,
		name : 'contactName'
	},
	{
		xtype : 'customtextfield',
		fieldLabel : 'Project Coordinator Email',
		allowBlank : false,
		maxWidth : 470,
		maxLength : 90,
		name : 'contactEmail'
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Project Coordinator Phone',
			width : '30%',
			maxWidth : 300,
			name : 'contactPhone'
    	}, {
    		xtype : 'displayfield',
			fieldLabel : 'Project UserId',
			labelWidth : 90,
			maxWidth : 170,
			width : '20%',
			margin : '0 0 0 10',
			name : 'projectUserId'
		} ]
	},
	{
		xtype : 'box',
		hidden : false,
		autoEl : {
			tag : 'hr'
		}
	}, 
	{
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Waive Mp',
			width : '30%',
			labelWidth : 140,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 250,
			name : 'isWaiveMP'
    	}, {
    		xtype : 'checkbox',
			fieldLabel : 'Ignore Premium OT',
			labelWidth : 120,
			maxWidth : 120,
			inputValue : 1,
			uncheckedValue : 0,
			width : '20%',
			margin : '0 0 0 10',
			name : 'isIgnorePremiumOT'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'Force Zero Scale',
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 130,
			width : '25%',
			margin : '0 0 0 30',
			name : 'isForceZeroScale'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'Use Costcode Mapping',
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			checked : true,
			maxWidth : 110,
			width : '20%',
			margin : '0 0 0 30',
			name : 'isUseCostCodeMapping'
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		margin : '0 0 5 0',
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Use French Hours',
			width : '30%',
			labelWidth : 140,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 250,
			name : 'isUseFrenchHours'
    	}, {
    		xtype : 'checkbox',
			fieldLabel : 'Aloow Walking Meals',
			labelWidth : 120,
			maxWidth : 120,
			checked : true,
			inputValue : 1,
			uncheckedValue : 0,
			width : '20%',
			margin : '0 0 0 10',
			name : 'isAllowWalkingMeals'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'Allow Pay Below Scale',
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 130,
			width : '25%',
			margin : '0 0 0 30',
			name : 'isAllowPayBelowScale'
		}, {
    		xtype : 'checkbox',
			fieldLabel : 'Travel at OT Prem Rate',
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			width : '20%',
			margin : '0 0 0 30',
			name : 'isTravelAtOTpremiumRate'
		} ]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'combo'
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Start Of Producers Wk',
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			name : 'startOfProducersWeek'
		}, {
			fieldLabel : 'Tracking Key Set',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'trackingKeySetId'
		}, {
			fieldLabel : 'Default Work Zone',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'defaultWorkZone'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'combo'
		},
		items : [ {
			fieldLabel : 'AM Dept',
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			name : 'amDepartment'
		}, {
			fieldLabel : 'Category',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			// listConfig : {
			// minWidth : 250
			// },
			bind : {
				store : '{projectCategoryList}'
			},
			name : 'projectCategory'
		}, {
			fieldLabel : 'Cost Group',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'costGroupId'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'combo'
		},
		items : [ {
			fieldLabel : 'Budget',
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{budgetList}'
			},
			listConfig : {
				minWidth : 150
			},
			name : 'budget'
		}, {
			fieldLabel : 'Hiring Location',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			valueField : 'hireLocationCode',
			displayField : 'hireLocationName',
			queryMode : 'local',
			forceSelection : true,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{hireLocationList}'
			},
			name : 'hireLocationId'
		}, {
			fieldLabel : 'Project Special Rule',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			listConfig : {
				minWidth : 250
			},
			bind : {
				store : '{specialRuleList}'
			},
			name : 'projectSpecialRule'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'combo'
		},
		items : [ {
			fieldLabel : 'Report Group',
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			name : 'reportGroupId'
		}, {
			fieldLabel : 'Billing Contact',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'clientBillingContactId'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			xtype : 'numberfield',
			fieldLabel : 'Am Job Num',
			hideTrigger : true,
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			maxLength : 8,
			name : 'amJobNumber'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Blank',
			labelWidth : 210,
			labelStyle : 'visibility:hidden;'
		}, {
			xtype : 'tbspacer',
			width : 95
		}, {
			fieldLabel : 'Default On-Prod',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isDefaulOnProd'
		}, {
			fieldLabel : 'No Billing Cutoffs',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isNoBillingCutOffs'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Wc Group',
			labelWidth : 140,
			width : '56%',
			maxWidth : 560,
			name : 'wcGroupId'
		}, {
			fieldLabel : 'Earning Type is Session',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isSession'
		}, {
			fieldLabel : 'Active',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isActive'
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			xtype : 'combo'
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Principal Photo Start Date',
			labelWidth : 140,
			width : '25%',
			maxWidth : 250,
			name : 'principalPhotoStartDate'
		}, {
			fieldLabel : 'Client/Production Job Number',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'clientProductionJobNumberId'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Signatory Number',
			labelWidth : 120,
			width : '25%',
			maxWidth : 250,
			margin : '0 0 0 10',
			name : 'signatoryNumber'
		}, {
			xtype : 'button',
			iconCls : 'magnifier-icon',
			tooltip : 'Find Signatory',
			// margin : '5 5 0 0',
			margin : '0 0 0 5',
			listeners : {
				click : 'onFindSignatoryBtnClick'
			}
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 140,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});