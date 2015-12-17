/**
 * Main's project - Project Employees form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'project-projectemployeeform',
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


	/*{
		xtype : 'form',
		border : false,
		reference : 'projectemployeesform',
		items : [ */
	/* hidden field value is used to save the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'Project Employee Id',
		maxWidth : 420,
		maxLength : 15,
		hidden : true,
		reference : 'txtProjectEmployeeId',
		name : 'projectEmployeeId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */{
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
				reference : 'txtLastName',
				name : 'lastName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'First Name',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				reference : 'txtFirstName',
				name : 'firstName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'SSN',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 100,
				reference : 'txtSSN',
				name : 'ssn'
			},
			{
				xtype : 'button',
				text : 'Lookup Employee',
				margin : '25 0 0 10',
				reference : 'btnLookupEmployee',
				handler : 'onLookupEmployeeBtnClick'
			},
			{
				xtype : 'button',
				text : 'Reimbursements',
				margin : '25 0 0 10',
				hidden : true,
				reference : 'btnReimbursement',
				handler : 'onReimbursementsBtnClick'
			}
			 /*{
				xtype : 'fieldcontainer',
				
				layout : 'vbox',
				fieldLabel : 'dummy',
				labelStyle : 'visibility:hidden;',
				items : [  ]
			},
			{
				xtype : 'fieldcontainer',
				margin : '0 0 0 10',
				layout : 'vbox',
				fieldLabel : 'dummy',
				labelStyle : 'visibility:hidden;',
				items : [  ]
			}*/ ]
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
				forceSelection : true,
				valueField : 'contractId',
				displayField : 'contractName',
				queryMode : 'local',
				reference : 'contractNameCmb',
				bind : {
					store : '{contractList}'
				},
				listConfig : {
					minWidth : 350
				},
				name : 'contractId',
				reference : 'contractNameCmb',
				listeners : {
					select : 'onContractSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 130,
				bind : {
					store : '{contractUnionComboListByContractId}'
				},
				valueField : 'contractUnionId',
				displayField : 'unionId',
				queryMode : 'local',
				forceSelection : true,
				name : 'contractUnionId',
				reference : 'contractUnoinLocalCmb',
				listeners : {
					select : 'onContractUnionLocalSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 130,
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
				forceSelection : true,
				name : 'contractUnionScheduleId',
				reference : 'contractUnoinScheduleCmb',
				listeners : {
					select : 'onContractUnionLocalScheduleSelect'
				}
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
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{amDepartmentList}'
				},
				reference : 'amDepartmentCmb',
				name : 'departmentId'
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
		layout :{
			type : 'vbox',
			pack : 'start'
		},
		items : [
		      {
		    	  xtype : 'form',
		    	  border : false,
		    	  layout : 'hbox',
		    	  defaults : {
		    		  width : 80
		    	  },
		    	  items : [
 		    	           {
						xtype : 'label',
						html : '',
						width : 105
					}, {
						xtype : 'label',
						html : '<br>Occupation',
						width : 130,
						labelWidth : 130
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : '<br>Pay Rate',
						width : 90
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : '<br>Unit',
						labelWidth : 100
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : '<br>Pay Prem. OT',
						labelWidth : 100
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : 'Ot Premium Based on (hrs)',
						labelWidth : 200
//						width : 90,
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : '<br>Gty Days',
						width : 70
					}, {
						xtype : 'label',
						margin : '0 0 0 10',
						html : '<br>Gty Hours',
						width : 70
					}
		    	           ]
		      },
		      {
		    	  xtype : 'form',
		    	  border : false,
		    	  layout : 'hbox',
		    	  margin : '5 0 0 0',
		    	  defaults : {
		    		  width : 80
		    	  },
		    	  items : [
 		    	           {
						xtype : 'label',
						html : 'Studio',
						width : 105
					}, {
						xtype : 'combo',
						fieldLabel : '',
						labelWidth : 130,
						width : 130,
						bind : {
							store : '{contractUnionScheduleOccupationComboListByScheduleId}'
						},
						listConfig : {
							minWidth : 350
						},
						valueField : 'contractUnionScheduleOccupationId',
						displayField : 'occupationCode',
						tpl: Ext.create('Ext.XTemplate',
				                '<tpl for=".">',
				                 '<div class="x-boundlist-item">',
				                   '{occupationCode} - {description}',
				                 '</div>',
				                '</tpl>'
						),
						queryMode : 'local',
						forceSelection : true,
						reference : 'contractUnoinScheduleOccupationCmb',
						name : 'contractUnionScheduleOccupationId'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						maxValue : 99,
						fieldLabel : '',
						width : 90,
						name : ''
					}, {
						xtype : 'combo',
						margin : '0 0 0 10',
						fieldLabel : '',
						labelWidth : 100,
						selectOnFocus : true,
						queryMode : 'local',
						forceSelection : true,
						name : ''
					}, {
						xtype : 'checkbox',
						margin : '0 0 0 10',
						fieldLabel : '',
						labelWidth : 100,
						name : ''
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						fieldLabel : '',
						labelWidth : 100,
						width : 70,
						maxLength : 9,
						name : ''
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 20',
						fieldLabel : '',
						width : 60,
						maxLength : 9,
						name : ''
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 20',
						fieldLabel : '',
						width : 60,
						maxLength : 9,
						name : ''
					}
		    	           ]
		      },
		      {
		    	  xtype : 'form',
		    	  border : false,
		    	  layout : 'hbox',
		    	  margin : '5 0 0 0',
		    	  defaults : {
		    		  width : 80
		    	  },
		    	  items : [
 		    	           {
						xtype : 'label',
						html : 'Distant',
						width : 105
					}, {
						xtype : 'displayfield',
						fieldLabel : '',
						labelStyle : 'visibility:hidden;',
						width : 130,
						labelWidth : 130
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						maxValue : 99,
						fieldLabel : '',
						width : 90,
						name : ''
					}, {
						xtype : 'displayfield',
						margin : '0 0 0 10',
						fieldLabel : '',
						labelStyle : 'visibility:hidden;',
						labelWidth : 100
					}, {
						xtype : 'displayfield',
						margin : '0 0 0 10',
						labelStyle : 'visibility:hidden;',
						fieldLabel : '',
						labelWidth : 100
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						fieldLabel : '',
						labelWidth : 100,
						width : 70,
						maxLength : 9,
						name : ''
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 20',
						fieldLabel : '',
						width : 60,
						maxLength : 9,
						name : ''
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 20',
						fieldLabel : '',
						width : 60,
						maxLength : 9,
						name : ''
					}
		    	           ]
		      }
		      
		      ]
	},
	
	{
		xtype : 'container',
		layout : 'hbox',
		defaults : {
//			padding : '5 0 0 5',
			labelSeparator : ''
		},
		items : [ {
			xtype : 'label',
			html : '',
			width : 105
		}, {
			xtype : 'label',
			html : 'Tk1',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk2',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk3',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk4',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk5',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk6',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk7',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk8',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk9',
			labelWidth : 80,
			width : 80
		}, {
			xtype : 'label',
			html : 'Tk10',
			labelWidth : 80,
			width : 80
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		items : [ {
			xtype : 'label',
			html : 'Studio',
			width : 105
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '0 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		defaults : {
			padding : '5 0 0 0',
			labelSeparator : ''
		},
		items : [ {
			xtype : 'label',
			html : 'Distant',
			width : 105
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		}, {
			xtype : 'customtextfield',
			fieldLabel : '',
			margin : '5 0 0 10',
			maxlength : 15,
			width : 70,
			name : ''
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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