/**
 * setup-contract work location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'setup-contractworklocationform',
			bodyPadding : '20 10 20 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				anchor : '100%',
				maxWidth : 400
			},

			items : [
			/* hidden field value is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'IdContractWork Locaion',
				hidden : true,
				name : 'id'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IdContract',
				hidden : true,
				reference : 'relatedContractId',
				name : 'idContract',
				allowblank : false
			},
			/* end of hidden */
			{
				xtype : 'combo',
				fieldLabel : 'Work Loc Name',
				allowBlank : false,
				name : 'idLocation',
				reference : 'workLocationName',
				bind : {
					store : '{locationCodeList}'
				},
				valueField : 'id',
				displayField : 'locName',
				queryMode : 'local',
				listeners : {
					select : 'onWorkLocationNameSelect'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Work Loc Code',
				allowBlank : false,
				editable : false,
				name : 'locCode1',
				reference : 'locCode'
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
			}

			]
		});