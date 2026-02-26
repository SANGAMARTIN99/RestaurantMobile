class Mutations {
  static const String login = r'''
    mutation Login($username: String!, $password: String!) {
      login(username: $username, password: $password) {
        user { id, username, email, firstName, lastName }
        profile { phone, address, role }
        accessToken
        refreshToken
      }
    }
  ''';

  static const String register = r'''
    mutation Register($input: RegisterInput!) {
      register(input: $input) {
        accessToken
        refreshToken
        user {
          id
          username
          email
          firstName
          lastName
        }
      }
    }
  ''';

  static const String updateTableStatus = r'''
    mutation UpdateTableStatus($input: UpdateTableStatusInput!) {
      updateTableStatus(input: $input) {
        success
        message
        table {
          id
          number
          status
        }
      }
    }
  ''';

  static const String updateOrderStatus = r'''
    mutation UpdateOrderStatus($input: UpdateOrderStatusInput!) {
      updateOrderStatus(input: $input) {
        success
        message
        order {
          id
          status
        }
      }
    }
  ''';

  static const String updateReservation = r'''
    mutation UpdateReservation($input: UpdateReservationInput!) {
      updateReservation(input: $input) {
        success
        message
        reservation {
          id
          date
          time
          guests
        }
      }
    }
  ''';

  static const String cancelReservation = r'''
    mutation CancelReservation($input: CancelReservationInput!) {
      cancelReservation(input: $input) {
        success
        message
      }
    }
  ''';

  static const String createOrder = r'''
    mutation CreateOrder($input: CreateOrderInput!) {
      createOrder(input: $input) {
        id
        status
        total
      }
    }
  ''';

  static const String addFavorite = r'''
    mutation AddFavorite($input: AddFavoriteInput!) {
      addFavorite(input: $input) {
        id
        menuItem { id }
      }
    }
  ''';

  static const String removeFavorite = r'''
    mutation RemoveFavorite($input: RemoveFavoriteInput!) {
      removeFavorite(input: $input) {
        success
      }
    }
  ''';

  static const String passwordReset = r'''
    mutation PasswordReset($input: PasswordResetInput!) {
      passwordReset(input: $input) {
        success
        message
      }
    }
  ''';

  static const String passwordResetConfirm = r'''
    mutation PasswordResetConfirm($input: PasswordResetConfirmInput!) {
      passwordResetConfirm(input: $input) {
        success
        message
      }
    }
  ''';
}
