/**
 * Main's project - Project Employees form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
	             'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeOccupationForm'],
	xtype : 'project-projectemployeeform',
	bodyPadding : '5 10 5 10',
	isClientEmpBtn : true,
	isEOREmpBtn : true,
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelAlign : 'top',
		labelSeparator : ''
	},
	items : [
			 {
				xtype : 'form',
				border : false,
				reference : 'projectemployeesform',
				items : [
						/*
						 * hidden field value is used to save the form
						 */
						{
							xtype : 'hiddenfield',
							fieldLabel : 'Project Employee Id',
							maxWidth : 420,
							maxLength : 15,
							hidden : true,
							reference : 'txtProjectEmployeeId',
							name : 'projectEmployeeId'
						},
						{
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
							items : [
									{
										xtype : 'hiddenfield',
										fieldLabel : 'Employee Id',
										reference : 'txtEmployeeId',
										name : 'clientEmployeeId'
									},
									{
										xtype : 'hiddenfield',
										fieldLabel : 'Eor Employee Id',
										reference : 'txtEorEmployeeId',
										name : 'eorEmployeeId'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Last Name',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										reference : 'txtLastName',
										name : 'lastName',
										allowBlank : false
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'First Name',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										reference : 'txtFirstName',
										name : 'firstName',
										allowBlank : false
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'SSN',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '25%',
										maxWidth : 100,
										reference : 'txtSSN',
										name : 'ssn',
										minLength : 9,
										maxLength : 9,
										allowBlank : false,
										listeners : {
											specialkey : 'onEnterKeyPressed'
										}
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
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Contract',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 380,
										forceSelection : true,
										valueField : 'contractId',
										displayField : 'contractName',
										queryMode : 'local',
										reference : 'contractNameCmb',
										bind : {
											store : '{contractComboListForClient}'
										},
										listConfig : {
											minWidth : 350
										},
										allowBlank : false,
										name : 'contractId',
										listeners : {
											select : 'onContractSelect'
										}
									},
									{
										xtype : 'displayfield',
										fieldLabel : 'Contract',
										fieldCls : 'displayfield-crew',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 380,
										hidden : true,
										reference : 'contractNameCmbDspField'
									},
									{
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
										allowBlank : false,
										name : 'contractUnionId',
										reference : 'contractUnoinLocalCmb',
										listeners : {
											select : 'onContractUnionLocalSelect'
										}
									},
									{
										xtype : 'displayfield',
										fieldLabel : 'Union Local',
										fieldCls : 'displayfield-crew',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 130,
										hidden : true,
										reference : 'contractUnoinLocalCmbDspField'
									},
									{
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
										allowBlank : false,
										name : 'contractUnionScheduleId',
										reference : 'contractUnoinScheduleCmb',
										listeners : {
											select : 'onContractUnionLocalScheduleSelect'
										}
									},
									{
										xtype : 'displayfield',
										fieldLabel : 'Schedule',
										fieldCls : 'displayfield-crew',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '25%',
										maxWidth : 130,
										hidden : true,
										reference : 'contractUnoinScheduleCmbDspField'
									}]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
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
										valueField : 'hireLocationId',
										displayField : 'hireLocationName',
										reference : 'hireLocationNameCmb',
										name : 'hireLocationId'/*,
										listeners : {
											change : 'onHireLocationSelect'
										}*/
									},
									/*{
										xtype : 'combo',
										selectOnFocus : true,
										allowBlank : false,
										fieldLabel : 'AM Dept',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 130,
										valueField : 'lookupId',
										displayField : 'value',
										queryMode : 'local',
										bind : {
											store : '{amDepartmentList}'
										},
										reference : 'amDepartmentCmb',
										name : 'departmentId'
									},*/
									{
										xtype : 'customtextfield',
										fieldLabel : 'Card Number',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 170,
										maxLength : 45,
										hidden : true,
										reference : 'txtCardNumber',
										name : 'cardNumber'
									}]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							cls : 'projEmpCb',
							margin : '0 0 3 0',
							defaults : {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0
							},
							items : [
									{

										fieldLabel : 'On Producer Week',
										labelWidth : 100,
										reference : 'cbOnProducerWeek',
										name : 'isOnProducerWeek'
									},
									{
										fieldLabel : 'Overtime Exempt',
										labelWidth : 100,
										margin : '0 0 0 10',
										reference : 'cbOvertimeExempt',
										name : 'isOvertimeExempt'
									},
									{
										fieldLabel : 'Allow Pay Below Scale',
										labelWidth : 130,
										margin : '0 0 0 10',
										reference : 'cbAllowPayBelowScale',
										name : 'isAllowPayBelowScale'
									},
									{
										fieldLabel : 'Pay Exp. on Sep. Check',
										labelWidth : 130,
										margin : '0 0 0 10',
										name : 'isPayExpenseSepCheck'
									}, {
										fieldLabel : 'Active',
										margin : '0 0 0 10',
										checked : true,
										name : 'isActive'
									} ]
						}
				]
			},
			{
				xtype : 'form',
				border : false,
				margin : '10 0 0 0',
				items : [
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [ {
								xtype : 'button',
								reference  : 'occ0',
								text : '1',
								value : 0,
//			                    enableToggle: true,
								listeners : {
									click : 'onOcc0BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 1,
								reference  : 'occ1',
//			                    enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc1BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 2,
								reference  : 'occ2',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc2BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 3,
								reference  : 'occ3',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc3BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 4,
								reference  : 'occ4',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc4BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 5,
								reference  : 'occ5',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc5BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 6,
								reference  : 'occ6',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc6BtnClick'
								}
							}, {
								xtype : 'button',
								text : '+',
								value : 7,
								reference  : 'occ7',
								hidden : true,
//								enableToggle: true,
								margin : '0 0 0 5',
								listeners : {
									click : 'onOcc7BtnClick'
								}
							}, {
								xtype : 'button',
								text : 'Delete Occ',
								reference  : 'deleteOcc',
								hidden : true,
								value : 'occDelete',
								margin : '0 0 0 15',
								listeners : {
									click : 'onDeleteOccBtnClick'
								}
							} ]
						},
						{
							xtype : 'fieldcontainer',
							padding : '5 5 0 0',
							layout : {
								type : 'vbox',
								pack : 'start'
							},
							items : [
							         {
							        	 xtype : 'project-projectemployeeoccupationform'
							         }
							]
						}]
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
					margin : '0 0 0 5',
					name : 'userId'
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
			} ]

});