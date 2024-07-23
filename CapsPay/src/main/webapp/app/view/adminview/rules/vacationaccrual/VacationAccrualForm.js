Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualForm',{
    extend : 'Ext.form.Panel',
    xtype: 'rules-vacationaccrualForm',
    requires:['CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'Ext.grid.plugin.RowExpander','CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel'],
    viewModel: {
        type: 'rules-vacationaccrual-viewmodel'
    },
    fieldDefaults : {
        labelSeparator : '',
        anchor : '100%'
    },
    items : [{
        xtype : 'grid',
        scrollable : true,
        border: true,
        columnLines:true,
        resizable: true,
        expandable: true,
        width: '70%',
        reference : 'vacationAccrualGrid',

        columns : [{
            text : 'SSN',
            dataIndex : 'last4SSN',
            flex : 1
        },{
            text : 'First Name',
            dataIndex : 'firstName',
            flex : 1
        },{
            text : 'Last Name',
            dataIndex : 'lastName',
            flex : 1
        },{
            text : 'Employee Type',
            maxWidth: 120,
            dataIndex : 'employeeType',
            flex : 1
        },{
            text : 'Hire Date',
            maxWidth: 120,
            dataIndex : 'hireDate',
            flex : 1
        },{
            text: 'Worked Hours',
            dataIndex: 'workedHours',
            flex: 1
        },{
            text: 'Vacation Accrued',
            dataIndex: 'vacationAccrued',
            flex: 1
        },{
            text: 'Vacation Taken',
            dataIndex: 'vacationTaken',
            flex: 1
        },{
            text: 'Vacation Available',
            dataIndex: 'vacationAvailable',
            flex: 1
        },{
            text: 'Eligible',
            maxWidth: 100,
            dataIndex: 'eligible',
            flex: 1
        },{
            text: 'Excluded from calculation',
            dataIndex: 'isExcludeFromCalculation',
            flex: 1
        }],bind : {
            store : '{vacationAccrualFormStore}'
        }
    }]
});
