package model;

public class Company {
    private String compID;
    private String compName;
    private String compNoPhone;
    private String compAddress;
    private String contactPerson;

    public Company() {}

    public Company(String compID, String compName, String compNoPhone, String compAddress, String contactPerson) {
        this.compID = compID;
        this.compName = compName;
        this.compNoPhone = compNoPhone;
        this.compAddress = compAddress;
        this.contactPerson = contactPerson;
    }

    public String getCompID() { return compID; }
    public void setCompID(String compID) { this.compID = compID; }

    public String getCompName() { return compName; }
    public void setCompName(String compName) { this.compName = compName; }

    public String getCompNoPhone() { return compNoPhone; }
    public void setCompNoPhone(String compNoPhone) { this.compNoPhone = compNoPhone; }

    public String getCompAddress() { return compAddress; }
    public void setCompAddress(String compAddress) { this.compAddress = compAddress; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }
}