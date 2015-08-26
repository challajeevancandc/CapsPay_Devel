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
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 160
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'IdProjects',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Project Name',
			labelWidth : 160,
			width : '43%',
			maxWidth : 440,
			maxLength : 45,
			allowBlank : false,
			name : 'projName'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Job Number',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '20%',
			maxWidth : 200,
			maxLength : 20,
			name : 'jobNumber'
		} ]
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 650,
		maxLength : 255,
		name : 'description'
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
			fieldLabel : 'Project Type',
			labelWidth : 160,
			width : '40%',
			maxWidth : 400,
			allowBlank : false,
			name : 'contractType'
		}, {
			fieldLabel : 'Option To Waive MP',
			labelWidth : 130,
			margin : '0 0 0 10',
			name : 'optionToWaiveMp',
		}, {
			fieldLabel : 'CWFT Exempt',
			labelWidth : 100,
			margin : '0 0 0 10',
			name : 'isCfwtExempt',
		}, {
			fieldLabel : 'Sick Time Accrual',
			checked : true,
			labelWidth : 120,
			margin : '0 0 0 10',
			name : 'isSickTimeAccrual',
		} ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 1',
			labelWidth : 160,
			width : '30%',
			maxWidth : 300,
			name : ''
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Zip1',
			hideTrigger : true,
			labelWidth : 40,
			width : '15%',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 2',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Zip2',
			labelWidth : 40,
			hideTrigger : true,
			width : '15%',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 10',
			name : ''
		}, ]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 3',
			labelWidth : 160,
			width : '30%',
			maxWidth : 300,
			name : ''
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Zip2',
			hideTrigger : true,
			labelWidth : 40,
			width : '15%',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Location 4',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : ''
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Zip4',
			labelWidth : 40,
			hideTrigger : true,
			width : '15%',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 10',
			name : ''
		}, ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Project Coordinator Name',
		width : '43%',
		maxWidth : 440,
		maxLength : 45,
		name : 'contactName'
	}, {
		xtype : 'fieldcontainer',
		fieldLabel : 'Default In/Out times',
		layout : 'hbox',
		hidden:true,
		defaults : {
		// padding : '0 0 0 10'
		},
		items : [ {
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 150,
			width : '15%',
			maxLength : 5,
			name : 'defaultTimeIn'
		}, {
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 150,
			width : '15%',
			margin : '0 0 0 5',
			maxLength : 5,
			name : 'defaultTimeOut'
		}, ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Project Coordinator Email',
		width : '43%',
		maxWidth : 440,
		maxLength : 90,
		name : 'contactEmail'
	},
	{
		xtype : 'fieldcontainer',
		fieldLabel : 'Default Meal Out/In',
		layout : 'hbox',
		hidden:true,
		defaults : {
		// padding : '0 0 0 10'
		},
		items : [ {
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 150,
			width : '15%',
			maxLength : 5,
			name : 'defaultTimeM1Out'
		}, {
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 150,
			width : '15%',
			margin : '0 0 0 5',
			maxLength : 5,
			name : 'defaultTimeM1In'
		}, ]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Project Coordinator Phone',
			labelWidth : 160,
			width : '30%',
			maxWidth : 300,
			maxLength : 15,
			name : 'contactPhone'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Project UserId',
			labelWidth : 120,
			margin : '0 0 0 10',
			name : 'projectUserId',
		} ]
	}, {
		xtype : 'box',
		hidden : false,
		autoEl : {
			tag : 'hr'
		}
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
			fieldLabel : 'Waive Up',
			labelWidth : 135,
//			hidden : true,
			name : 'waiveMp'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Blank',
			labelWidth : 170,
			hidden:true,
			labelStyle : 'visibility:hidden;'
		}, {
			xtype : 'tbspacer',
			width : 3
		}, {
			fieldLabel : 'Ignore Premium OT',
			labelWidth : 135,
			margin : '0 0 0 10',
			name : 'ignorePremiumOt'
		}, {
			fieldLabel : 'Force Zero Scale',
			labelWidth : 140,
			margin : '0 0 0 10',
			name : 'forceZeroScale'
		}, {
			fieldLabel : 'Use Costcode Mapping',
			labelWidth : 150,
			disabled : true,
			margin : '0 0 0 10',
			name : 'useCostcodeMapping'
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
			fieldLabel : 'Use French Hours',
			labelWidth : 140,
			name : 'useFrenchHours'
		}, {
			fieldLabel : 'Allow Walking Meals',
			labelWidth : 135,
			margin : '0 0 0 10',
			name : 'allowWalkingMeals'
		}, {
			fieldLabel : 'Allow Pay Below Scale',
			labelWidth : 140,
			margin : '0 0 0 10',
			name : 'allowPayBelowScale'
		}, {
			fieldLabel : 'Travel at OT Prem Rate',
			labelWidth : 150,
			margin : '0 0 0 10',
			name : 'travelAtOtPremRate'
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
			name : 'idtrackingKeySet'
		}, {
			fieldLabel : 'Default Work Zone',
			labelWidth : 120,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'workZone'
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
			name : 'amDept'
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
			name : 'idcostGroup'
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
			name : ''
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
			name : 'budget'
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
			name : 'idReportGroup'
		}, {
			fieldLabel : 'Billing Contact',
			labelWidth : 110,
			width : '30%',
			maxWidth : 300,
			margin : '0 0 0 10',
			name : 'idClientBillingContact'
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
			name : 'amJobNum'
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
			name : 'defaultOnProd'
		}, {
			fieldLabel : 'No Billing Cutoffs',
			labelWidth : 120,
			// margin : '0 0 0 10',
			name : 'isNoBillingCutoffs'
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
			name : 'idWcGroup'
		}, {
			fieldLabel : 'Earning Type is Session',
			labelWidth : 120,
			margin : '0 0 0 10',
			name : 'isSession'
		}, {
			fieldLabel : 'Active',
			labelWidth : 120,
			// margin : '0 0 0 10',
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
			name : 'idclientProdJobNum'
		}, {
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
		}, ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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