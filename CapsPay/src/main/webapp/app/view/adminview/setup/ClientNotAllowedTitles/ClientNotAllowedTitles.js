/**
 * Admin's setup - Contract Union Schedule Occupation detail view    
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitles', {
	extend: 'Ext.form.Panel',
	xtype: 'setup-clientnotallowedtitles',
	title: 'Client Not Allowed Titles',
	requires: ['Ext.container.Container', 'CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesModel', 'CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesController',
		'CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesForm'],
	controller: 'setup-ClientNotAllowedTitles-viewctrl',
	viewModel: {
		type: 'setup-clientnotallowedtitles-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference: 'clientNotAllowedTitlesGrid',
	formReference: 'clientNotAllowedTitlesForm',
	// End
	layout: {
		type: 'border',
		align: 'stretch',
		pack: 'start'
	},
	items: [{
		xtype: 'customgrid',
		enableGridFilter: true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName: 'CapsPay.model.setup.ClientNotAllowedTitle',
		reference: 'clientNotAllowedTitlesGrid',
		selModel: {
			mode: 'MULTI'
		},
		tbar: [{
			xtype: 'combo',
			selectOnFocus: true,
			forceSelection: true,
			fieldLabel: 'Contract Name',
			cls: 'tbLblCls',
			labelSeparator: '',
			valueField: 'contractId',
			displayField: 'contractName',
			emptyText: 'Select Contract...',
			reference: 'gridContractNameCmb',
			name: 'contractId',
			queryMode: 'local',
			width: '40%',
			maxWidth: 300,
			listConfig: {
				minWidth: 300
			},
			bind: {
				store: '{getContractList}'
			},
			listeners: {
				select: 'onContractSelect'
			}
		}, {
			xtype: 'combo',
			selectOnFocus: true,
			forceSelection: true,
			fieldLabel: 'Union Local',
			cls: 'tbLblCls',
			labelSeparator: '',
			bind: {
				store: '{contractUnionComboListByContractId}'
			},
			valueField: 'contractUnionId',
			displayField: 'unionId',
			queryMode: 'local',
			name: 'contractUnionId',
			reference: 'gridContractUnoinLocalCmb',
			emptyText: 'Select Union...',
			maxWidth: 200,
			labelWidth: 80,
			width: '25%',
			listeners: {
				select: 'onContractUnionLocalSelect'
			}
		}, {
			xtype: 'combo',
			selectOnFocus: true,
			forceSelection: true,
			fieldLabel: 'Schedule',
			cls: 'tbLblCls',
			labelSeparator: '',
			bind: {
				store: '{contractUnionScheduleComboListByUnionId}'
			},
			valueField: 'contractUnionScheduleId',
			displayField: 'scheduleCode',
			queryMode: 'local',
			name: 'contractUnionScheduleId',
			emptyText: 'Select Schedule...',
			maxWidth: 200,
			labelWidth: 70,
			width: '25%',
			reference: 'contractUnionScheduleCombo',
			listeners: {
				select: 'onContractUnionLocalScheduleSelect',
				
			}
		}],

		columns: [
			{
				text: 'Occ Code',
				dataIndex: 'occCode',
				// flex : 1,
				minWidth: 120,
				filterField: true
			}, {
				text: 'Job Titles',
				dataIndex: 'description',
				flex: 1,
				minWidth: 330,
				filterField: true
			},
			{
			text : 'Allowed For Corp',
			dataIndex : 'isNotAllowedForCorp',
			minWidth : 120,
			filterField: true
		},{
			text : 'ClientNotAllowedTitleId',
			dataIndex : 'clientNotAllowedTitleId',
			hidden : true,
			// flex : 1,
			minWidth : 150
		}],
		region: 'center',
		bind: {      
			store: '{setupClientNotAllowedTitlesList}'
		},
		flex: 1,
		split: true
	}, {
		xtype: 'setup-clientnotallowedtitlesform',
		url: 'clientNotAllowedTitlesController/saveOrUpdateClientNotAllowedTitles',
		region: 'south',
		flex: 2,
		maxHeight: 330,
		split: true,
		collapsible: true,
		hideCollapseTool: true,
		header: false,
		permissionType: 'HgScheduleOccupation',
		reference: 'clientNotAllowedTitlesForm'
	}]
});