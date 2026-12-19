/*
 * Online Bookstore and Order Processing System
 * StaffCustomerDemo.java : multiple inheritance example (EER "StaffCustomer" note)
 *
 * In the EER diagram a person who works at the bookstore and also buys from it
 * is a StaffCustomer: both a Customer and an Employee. Java classes cannot extend
 * two classes, but a class can implement two interfaces, so StaffCustomer gets
 * the behaviour of both roles.
 *
 * In the database this is NOT a table. The same person simply has one row in
 * CUSTOMER and one row in EMPLOYEE. Java class inheritance and relational table
 * mapping are separate concerns.
 *
 * Compile and run (needs a JDK 17 or newer):
 *   javac StaffCustomerDemo.java
 *   java StaffCustomerDemo
 */
import java.util.ArrayList;
import java.util.List;

public class StaffCustomerDemo {

    /** Shared by every person: the composite attribute Name = first + last. */
    static abstract class Person {
        protected final String firstName;
        protected final String lastName;

        Person(String firstName, String lastName) {
            this.firstName = firstName;
            this.lastName = lastName;
        }

        String fullName() {
            return firstName + " " + lastName;
        }
    }

    /** Role 1: someone who buys books (maps to table CUSTOMER). */
    interface Customer {
        int customerId();
        String email();
        default String placeOrder(String isbn, int quantity) {
            return "Customer " + customerId() + " ordered " + quantity + " x " + isbn;
        }
    }

    /** Role 2: someone who works for the store (maps to table EMPLOYEE). */
    interface Employee {
        int employeeId();
        double salary();
        default String role() {
            return "Employee";
        }
    }

    /** Employee subclass from the EER: SupportAgent (maps to table SUPPORTAGENT). */
    interface SupportAgent extends Employee {
        String language();
        @Override
        default String role() {
            return "Support agent (" + language() + ")";
        }
    }

    /** An ordinary customer. */
    static class RegularCustomer extends Person implements Customer {
        private final int id;
        private final String email;

        RegularCustomer(int id, String first, String last, String email) {
            super(first, last);
            this.id = id;
            this.email = email;
        }

        public int customerId() { return id; }
        public String email()   { return email; }
    }

    /**
     * Multiple inheritance: a StaffCustomer is a Person, a Customer AND an Employee
     * (here a SupportAgent) at the same time.
     */
    static class StaffCustomer extends Person implements Customer, SupportAgent {
        private final int customerId;
        private final int employeeId;
        private final String email;
        private final double salary;
        private final String language;

        StaffCustomer(int customerId, int employeeId, String first, String last,
                      String email, double salary, String language) {
            super(first, last);
            this.customerId = customerId;
            this.employeeId = employeeId;
            this.email = email;
            this.salary = salary;
            this.language = language;
        }

        public int customerId()  { return customerId; }
        public String email()    { return email; }
        public int employeeId()  { return employeeId; }
        public double salary()   { return salary; }
        public String language() { return language; }

        /** Staff get a discount: behaviour that needs both roles. */
        double staffPrice(double listPrice) {
            return listPrice * 0.90;
        }
    }

    public static void main(String[] args) {
        RegularCustomer ayesha = new RegularCustomer(1, "Ayesha", "Khan", "ayesha.khan@example.com");
        StaffCustomer nadia = new StaffCustomer(10, 2, "Nadia", "Aslam",
                "nadia.aslam@example.com", 120000, "Urdu");

        List<Customer> customers = new ArrayList<>();
        customers.add(ayesha);
        customers.add(nadia);          // a StaffCustomer can be used as a Customer

        List<Employee> staff = new ArrayList<>();
        staff.add(nadia);              // ... and as an Employee

        System.out.println("Customers:");
        for (Customer c : customers) {
            System.out.println("  " + ((Person) c).fullName() + " <" + c.email() + "> -> "
                    + c.placeOrder("9789690000011", 1));
        }

        System.out.println("Employees:");
        for (Employee e : staff) {
            System.out.println("  " + ((Person) e).fullName() + ", " + e.role()
                    + ", salary " + e.salary());
        }

        System.out.println("Staff price of a 2400 PKR book for " + nadia.fullName()
                + ": " + nadia.staffPrice(2400) + " PKR");
        System.out.println("In Oracle: Nadia has one row in CUSTOMER (id "
                + nadia.customerId() + ") and one row in EMPLOYEE (id " + nadia.employeeId() + ").");
    }
}
