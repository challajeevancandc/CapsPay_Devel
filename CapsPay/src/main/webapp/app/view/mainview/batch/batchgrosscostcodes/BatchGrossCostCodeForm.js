/**
 * Batch - Batch Gross Cost Code form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'batch-batchgrosscostcodeform',
			bodyPadding : '5 10 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				anchor : '100%'
//				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'batchGrossCostCodeId',
				hidden : true,
				name : 'batchGrossCostCodeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Htg Pay Code',
				bind : {
					store : '{htgPayCodeComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'htgPayCode',
				displayField : 'description',
				queryMode : 'local',
				name : 'htgPayCode'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Multiplier',
				maxLength : 5,
				maxWidth : 250,
				name : 'multiplier'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day Number',
				bind : {
					store : '{dayNumberComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				//forceSelection : true,
				valueField : 'dayNumber',
				displayField : 'description',
				queryMode : 'local',
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day of Week',
				bind : {
					store : '{dayOfWeekComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'dayOfWeek',
				displayField : 'dayOfWeekDescription',
				queryMode : 'local',
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Contract Name',
				bind : {
					store : '{contractList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				//forceSelection : true,
				valueField : 'contractId',
				displayField : 'contractName',
				reference : 'contractNameCmb',
				queryMode : 'local',
				name : 'contractId',
				listeners : {
					select : 'onContractSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				//allowBlank : false,
				bind : {
					store : '{contractUnionComboListByContractId}'
				},
				valueField : 'contractUnionId',
				displayField : 'unionId',
				queryMode : 'local',
				//forceSelection : true,
				name : 'contractUnionId',
				reference : 'contractUnoinLocalCmb',
				listeners : {
					select : 'onContractUnionLocalSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				maxWidth : 400,
//				allowBlank : false,
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
				//forceSelection : true,
				name : 'contractUnionScheduleId',
				reference : 'contractUnoinScheduleCmb',
				listeners : {
					select : 'onContractUnionLocalScheduleSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				maxWidth : 400,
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
				//forceSelection : true,
				reference : 'contractUnoinScheduleOccupationCmb',
				name : 'contractUnionScheduleOccupationId'
			}, {
				xtype : 'fieldcontainer',
				reference : 'trackingKeysFieldSet',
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
					reference : 'tk1Name',
					maxWidth : 150,
					maxLength : 20,
					allowBlank : false,
					name : 'tk1Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					reference : 'tk2Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk2Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					reference : 'tk3Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk3Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					reference : 'tk4Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk4Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					reference : 'tk5Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk5Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					reference : 'tk6Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk6Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					reference : 'tk7Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk7Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					reference : 'tk8Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk8Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					reference : 'tk9Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk9Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					reference : 'tk10Name',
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
					labelWidth : 120,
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
			}
	 ]

		});