package model;

public class Company {
    private int compID;
    private String compName;
    private String compNoPhone;
    private String compAddress;
    private String contactPerson;
    private int userID;

    public Company() {}

    public Company(int compID, String compName, String compNoPhone, String compAddress, String contactPerson, int userID) {
        this.compID = compID;
        this.compName = compName;
        this.compNoPhone = compNoPhone;
        this.compAddress = compAddress;
        this.contactPerson = contactPerson;
        this.userID = userID;
    }

    public int getCompID() { return compID; }
    public void setCompID(int compID) { this.compID = compID; }

    public String getCompName() { return compName; }
    public void setCompName(String compName) { this.compName = compName; }

    public String getCompNoPhone() { return compNoPhone; }
    public void setCompNoPhone(String compNoPhone) { this.compNoPhone = compNoPhone; }

    public String getCompAddress() { return compAddress; }
    public void setCompAddress(String compAddress) { this.compAddress = compAddress; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }

    public int getUserID() { return userID; }
    public void setUserID(int userID) { this.userID = userID; }
}