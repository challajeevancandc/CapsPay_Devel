/**
 * Client - Client Gross Cost Code form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'client-clientgrosscostcodeform',
			bodyPadding : '5 10 5 10',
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
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'ClientGrossCostCodeId',
				hidden : true,
				name : 'clientGrossCostCodeId'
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
			},
			{
				xtype : 'numberfield',
				fieldLabel : 'Multiplier',
				maxLength : 5,
				minValue: 0,
				hideTrigger: true,
				keyNavEnabled: false,
				mouseWheelEnabled: false,
				allowDecimals : false,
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
				bind : {
					store : '{contractUnionComboListByContractId}'
				},
				valueField : 'contractUnionId',
				displayField : 'unionId',
				queryMode : 'local',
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
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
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
				layout :{
					type:'hbox',
					align : 'stretch',
					pack:'start'
				},
				reference : 'trackingKeysFieldSet',
				anchor : '100%',
				defaults:{
					labelAlign:'top',
					labelSeparator:'',
					width:'9%',
					hidden : false
				},
				
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Tk1 Val',
					maxWidth : 150,
					maxLength : 20,
					allowBlank : false,
					reference : 'tk1Name',
					name : 'tk1Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk2Name',
					name : 'tk2Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk3Name',
					name : 'tk3Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk4Name',
					name : 'tk4Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk5Name',
					name : 'tk5Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk6Name',
					name : 'tk6Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk7Name',
					name : 'tk7Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk8Name',
					name : 'tk8Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk9Name',
					name : 'tk9Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk10Name',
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