/**
 * setup-contract work location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'setupcontractworklocationform',
			bodyPadding : '20 10 20 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},

			items : [
			/* hidden field value is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'IdContractWork Locaion',
				hidden : true,
				labelWidth : 180,
				name : 'id',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IdContract',
				hidden : true,
				reference : 'relatedContractId',
				labelWidth : 180,
				name : 'idContract',
				allowblank : false,
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IsDeleted',
				hidden : true,
				labelWidth : 180,
				name : 'deleted',
				anchor : '70%'
			},
			/* end of hidden */
			{
				xtype : 'combo',
				fieldLabel : 'Work Loc Name',
				allowBlank : false,
				labelWidth : 180,
				name : 'idLocation',
				reference : 'workLocationName',
				anchor : '70%',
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
				labelWidth : 180,
				name : 'locCode1',
				reference : 'locCode',
				anchor : '70%'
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