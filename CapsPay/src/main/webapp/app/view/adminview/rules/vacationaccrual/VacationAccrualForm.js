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
    items: [{
        xtype: 'customgrid',
        scrollable : 'y',
        border: true,
        columnLines:true,
        resizable: false,
        expandable: true,
        width: '70%',
        height: 400,
        reference: 'vacationAccrualGrid',
        columns: [{
            text: 'SSN',
            dataIndex: 'last4SSN',
           flex: 1

        }, {
            text: 'First Name',
            dataIndex: 'firstName',
            flex : 1.3,

        }, {
            text: 'Last Name',
            dataIndex: 'lastName',
            flex : 1.3
        }, {
            text: 'Employee Type',
            flex: 1,
            dataIndex: 'employeeType'
        }, {
            text: 'Hire Date',
            flex: 0.9,
            dataIndex: 'hireDate'
        }, {
        height: 400,
        reference: 'vacationAccrualGrid',
        columns: [{
            text: 'SSN',
            dataIndex: 'last4SSN',
            flex: 1

        }, {
            text: 'First Name',
            dataIndex: 'firstName',
            flex : 1.3,

        }, {
            text: 'Last Name',
            dataIndex: 'lastName',
            flex : 1.3
        }, {
            text: 'Employee Type',
            flex: 1,
            dataIndex: 'employeeType'
        }, {
            text: 'Hire Date',
            flex: 0.9,
            dataIndex: 'hireDate'
        }, {
            text: 'Worked Hours',
            dataIndex: 'workedHours',
            flex: 1
        }, {
            text: 'Vacation Accrued',
            dataIndex: 'vacationAccrued',
            flex : 1.15
        }, {
            text: 'Vacation Taken',
            dataIndex: 'vacationTaken',
            flex: 1
        }, {
            text: 'Vacation Available',
            dataIndex: 'vacationAvailable',
            flex: 1.15
        }, {
            text: 'Eligible',
            flex: 0.75,
            dataIndex: 'eligible'

        }, {
            text: 'Excluded from calculation',
            dataIndex: 'isExcludeFromCalculation',
            flex : 1.6

        }],
        bind: {
            store: '{vacationAccrualFormStore}'
        }
    }]
});
