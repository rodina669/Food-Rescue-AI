namespace FoodRescue.DTOs;

public static class Patterns
{
    // English digits only: Phone column is VARCHAR
    public const string Phone = @"^\+?[0-9]{8,15}$";
    public const string PhoneError = "Phone must be 8-15 English digits.";

    public const string Password = @"^(?=.*[A-Za-z])(?=.*[0-9]).{8,100}$";
    public const string PasswordError = "Password must be at least 8 characters with a letter and a number.";
}
