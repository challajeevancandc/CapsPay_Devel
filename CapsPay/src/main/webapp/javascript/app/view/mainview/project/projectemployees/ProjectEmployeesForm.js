/**
 * Main's project - Project Employees form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployees.ProjectEmployeesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'project-projectemployeesform',
	bodyPadding : '5 10 5 10',
	isClientEmpBtn : true,
	isEOREmpBtn : true,
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'// ,
	// labelWidth : 150
	},
	fieldDefaults : {
		msgTarget : 'side',
		// anchor : '100%',
		labelAlign : 'top',
		labelSeparator : ''
	// labelStyle: 'font-weight:bold'
	},
	items : [

	// {
	// xtype : 'form',
	// border : false,
	// reference : 'restviolationrulesdetailsform',
	// items : []
	//
	// },

	/*{
		xtype : 'form',
		border : false,
		reference : 'projectemployeesform',
		items : [ */{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Last Name',
				labelWidth : 130,
				// margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				name : 'lastName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'First Name',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				name : 'firstName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'SSN',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 100,
				name : 'ssn'
			},
			 {
				xtype : 'fieldcontainer',
				margin : '0 0 0 10',
				layout : 'vbox',
				fieldLabel : 'dummy',
				labelStyle : 'visibility:hidden;',
				items : [ {
					xtype : 'button',
					text : 'Lookup Employee',
					reference : 'btnLookupEmployee',
					handler : 'onLookupEmployeeBtnClick'
				} ]
			},
			 {
				xtype : 'fieldcontainer',
				margin : '0 0 0 10',
				layout : 'vbox',
				fieldLabel : 'dummy',
				labelStyle : 'visibility:hidden;',
				items : [ {
					xtype : 'button',
					text : 'Reimbursements',
					reference : 'btnReimbursement',
					handler : 'onReimbursementsBtnClick'
				} ]
			} ]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Contract',
				labelWidth : 130,
				// margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				name : 'idcontract'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 130,
				name : 'idunioncontract'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 130,
				name : 'idschedule'
			} ]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Hire Location',
				labelWidth : 130,
				// margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				bind : {
					store : '{hireLocationComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				forceSelection : true,
				valueField : 'hireLocationCode',
				displayField : 'hireLocationName',
				reference : 'hireLocationNameCmb',
				name : 'idunionJurisdiction',
				listeners : {
					change : 'onHireLocationSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'AM Dept',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 130,
				name : 'amDept'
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

				fieldLabel : 'On Producer Week',
				labelWidth : 100,
				name : 'onProducerWeek'
			}, {
				fieldLabel : 'Overtime Exempt',
				labelWidth : 100,
				margin : '0 0 0 10',
				name : 'overtimeExempt'
			}, {
				fieldLabel : 'Allow Pay Below Scale',
				labelWidth : 130,
				margin : '0 0 0 10',
				name : 'allowPayBelowScale'
			}, {
				fieldLabel : 'Pay Exp. on Sep. Check',
				labelWidth : 130,
				margin : '0 0 0 10',
				name : 'payExpSepCheck'
			}, {
				fieldLabel : 'Active',
				margin : '0 0 0 10',
				checked : true,
				name : 'isActive'
			} ]
		},
		/*]

	}, */
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'button',
			text : '1',
			listeners : {
				click : 'onOccBtn1Click'
			}
		}, {
			xtype : 'button',
			text : '+',
			margin : '0 0 0 5',
			listeners : {
				click : 'onOccBtnClick'
			}
		} ]
	},

	/* Occuption, Pay rate, units, gty hour n days */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			labelStyle : 'visibility:hidden'
		}, {
			columnWidth : .15,
			xtype : 'label',
			html : '<br>Occupation'
		}, {
			columnWidth : .10,
			xtype : 'label',
			html : '<br>Pay Rate'
		}, {
			columnWidth : .05,
			xtype : 'label',
			html : '<br>Units'
		}, {
			columnWidth : .10,
			xtype : 'label',
			html : 'Pay Prem.<br>OT'
		}, {
			columnWidth : .10,
			xtype : 'label',
			html : 'OT Premium<br>Based on (hrs)'
		}, {
			columnWidth : .07,
			xtype : 'label',
			html : 'Gty Days'
		}, {
			columnWidth : .07,
			xtype : 'label',
			html : 'Gty Hours'
		} ]
	},
	/* end of fifth Row */

	/* six Row */

	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			text : 'Studio'
		}, {
			xtype : 'hiddenfield',
			name : 'studio',
			padding : '0 0 0 5',
			value : '1'
		}, {
			columnWidth : .15,
			xtype : 'combo',
			selectOnFocus : true,
			padding : '0 0 0 5',
			name : 'idscheduleoccupation',
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 8,
			name : 'payRate',
		}, {
			columnWidth : .05,
			xtype : 'combo',
			selectOnFocus : true,
			padding : '0 0 0 5',
			name : 'rateUnits',
		}, {
			columnWidth : .10,
			xtype : 'checkbox',
			padding : '0 0 0 5',
			name : 'payPremiumOT',
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 8,
			name : 'payPremiumOTBasedOn',
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 8,
			name : 'guaranteeDays',
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 8,
			name : 'guaranteeHours',
		} ]
	},

	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			text : 'Distant'
		}, {
			xtype : 'hiddenfield',
			name : 'distant',
			padding : '5 0 0 5',
			value : '2'
		}, {
			columnWidth : .15,
			xtype : 'displayfield',
			labelStyle : 'visibility:hidden;',
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 8,
			name : 'distantPayRate',
		}, {
			columnWidth : .05,
			xtype : 'displayfield',
			labelStyle : 'visibility:hidden;',
		}, {
			columnWidth : .10,
			xtype : 'displayfield',
			labelStyle : 'visibility:hidden;',
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 8,
			name : 'distantPayPremiumOTBasedOn',
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 8,
			name : 'distantGuaranteeDays',
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 8,
			name : 'distantGuaranteeHours',
		} ]
	},
	
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			labelStyle : 'visibility:hidden'
		}, {
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk1'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk2'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk3'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk4'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk5'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk6'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk7'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk8'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk9'
		},{
			columnWidth : .08,
			xtype : 'label',
			text : 'Tk10'
		}, ]
	},
	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			text : 'Studio'
		}, {
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		}, {
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '0 0 0 5',
			maxLength : 6,
			name : ''
		}]
	},
	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .08,
			xtype : 'label',
			padding : '5 0 0 0',
			text : 'Distant'
		}, {
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		}, {
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		},{
			columnWidth : .08,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 5',
			maxLength : 6,
			name : ''
		}]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		fieldDefaults : {
			labelAlign : 'left',
			labelSeparator : ''
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 100,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	}
 ]

});