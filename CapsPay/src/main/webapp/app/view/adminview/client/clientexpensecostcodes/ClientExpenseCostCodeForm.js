/**
 * Client - Client Expense Cost Code form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'client-clientexpensecostcodeform',
			bodyPadding : '5 10 10 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			fieldDefaults :{
				labelWidth : 120,
				anchor : '100%',
				labelSeparator : ''
			},
			defaults : {
//				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'ClientExpenseCostCodeId',
				hidden : true,
				name : 'clientExpenseCostCodeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			}, 
//			{
//				xtype : 'displayfield',
//				fieldLabel : 'contractType',
//				hidden : true,
//				reference : 'dspContractType',
//				name : 'contractType'
//			},
			/* eof the hidden field */
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				maxWidth : 400,
				allowBlank : false,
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
					change : 'onContractUnionLocalSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				maxWidth : 400,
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
					change : 'onContractUnionLocalScheduleSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				maxWidth : 400,
//				allowBlank : false,
				bind : {
					store : '{contractUnionScheduleOccupationComboListByScheduleId}'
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
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				bind : {
					store : '{budgetList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'lookupName',
				displayField : 'value',
				queryMode : 'local',
				name : 'budget'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Hiring Location',
				maxLength : 128,
//				allowBlank : false,
				bind : {
					store : '{hiringLocationComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				queryMode : 'local',
				forceSelection : true,
				valueField : 'hireLocationId',
				displayField : 'hireLocationName',
				name : 'hireLocationId',
				reference : 'cmbHireLocationName',
				/*listeners : {
					select : 'onHireLocationNameSelect'
				},*/
				name : 'hireLocationId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work Zone',
				maxWidth : 400,
//				allowBlank : false,
				bind : {
					store : '{workZoneComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				valueField : 'workZone',
				displayField : 'workZone',
				queryMode : 'local',
				forceSelection : true,
				name : 'workZone',
				reference : 'workZoneCmb'/*,
				listeners : {
					change : 'onWorkZoneSelect'//'onContractUnionLocalSelect'
				}*/
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Prod',
				bind : {
					store : '{prodComboList}'
				},
				maxWidth : 250,
				valueField : 'prod',
				displayField : 'prod',
				queryMode : 'local',
				name : 'prod'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				bind : {
					store : '{expenseComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'expenseDefinitionId',
				displayField : 'expenseCode',
				queryMode : 'local',
				reference : 'expenseDefinitionCmb',
				name : 'expenseDefinitionId'
			}, 
			{
				xtype : 'container',
				layout :{
					type:'hbox',
					align : 'stretch',
					pack:'start'
				},
				anchor : '100%',
//				padding : '5 5 0 0',
				defaults:{
					labelAlign:'top',
					labelSeparator:'',
					width:'9%',
					hidden : false
				},
				
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Tk1 Val',
					allowBlank : false,
					maxWidth : 150,
					maxLength : 20,
					name : 'tk1Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk2Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk3Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk4Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk5Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk6Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk7Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk8Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk9Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk10Value'
				}  ]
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