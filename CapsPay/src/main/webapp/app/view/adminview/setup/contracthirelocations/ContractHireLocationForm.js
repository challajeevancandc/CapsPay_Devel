/**
 * setup-contract hire location form
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'setup-contracthirelocationform',
			bodyPadding : '5 0 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			fieldDefaults :{
				labelWidth : 100,
				labelSeparator : ''
			},
			defaults : {
				anchor : '100%',
				maxWidth : 400
			},
			items : [
			/* hiiden for field is used to save the form*/
			{
				xtype : 'customtextfield',
				fieldLabel : 'ContractHireLocation Id',
				hidden : true,
				name : 'contractHireLocationId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/*eof of hidden field*/
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Hire Loc Name',
				maxLength : 128,
				allowBlank : false,
				bind : {
					store : '{hireLocationList}'
				},
				queryMode : 'local',
				forceSelection : true,
				valueField : 'hireLocationId',
				displayField : 'hireLocationName',
				name : 'unionJurisdictionId',
				reference : 'cmbHireLocationName',
				listeners : {
					select : 'onHireLocationNameSelect'
				},
				name : 'hireLocationId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Hire Loc Code',
				name : 'hireLocationCode',
				reference : 'txtHireLocationCode'
			}, {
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
			} ]
		});