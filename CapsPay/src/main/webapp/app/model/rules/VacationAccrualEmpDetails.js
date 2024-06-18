Ext.define('CapsPay.model.rules.VacationAccrualEmpDetals', {
    extend: 'Ext.data.Model',
    fields: [{
        name: 'maskedSSN',
        type: 'string'
    },{
        name: 'firstName',
        type: 'string'
    },{
        name: 'lastName',
        type: 'string'
    },{
        name: 'employeeType',
        type: 'string'
    },{
        name: 'hireDate',
        type: 'string'
    },{
        name:'totalWorkedHours',
        type:'float'
    },{
        name:'totalVacationAccruedHours',
        type:'float'
    },{
        name:'totalVacationTakenHours',
        type:'float'
    },{
        name:'totalVacationAvailable',
        type:'float'
    },{
        name:'eligible',
        type:'string'
    },{
        name:'checkNumbers',
        type:'string'
    },{
        name:'workedHours',
        type:'float'
    },{
        name:'vacationAccruedHours',
        type:'float'
    },{
        name:'vacationTakenHours',
        type:'float'
    }]
});