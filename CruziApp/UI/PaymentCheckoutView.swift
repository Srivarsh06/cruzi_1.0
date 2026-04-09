// MARK: - PaymentCheckoutView.swift
// Post–Book Ride: card on file + charge timing copy (Stripe to be wired later).

import SwiftUI

struct PaymentCheckoutView: View {
    var ride: Ride
    var onComplete: () -> Void

    @State private var cardNumber = ""
    @State private var expiry = ""
    @State private var cvc = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    tripSummary

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Split savings", systemImage: "person.3.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(CruziTheme.neonGreen)
                        Text("The more riders on this trip, the lower your share can be. Final price may adjust as seats fill.")
                            .font(.system(size: 14))
                            .foregroundColor(CruziTheme.textSecondary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(CruziTheme.accentSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(CruziTheme.neonGreen.opacity(0.35), lineWidth: 1)
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Payment")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(CruziTheme.textSecondary)
                        Text("Checkout will connect to Stripe in a future update. This screen is a placeholder for that flow.")
                            .font(.system(size: 13))
                            .foregroundColor(CruziTheme.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("How you’re charged")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(CruziTheme.textSecondary)
                        Text("We’ll securely store your card on file. You are not charged when you tap below.")
                            .font(.system(size: 14))
                            .foregroundColor(CruziTheme.textPrimary)
                        Text("You’ll only be charged after your driver accepts the ride, and the payment finalizes when the trip actually starts.")
                            .font(.system(size: 14))
                            .foregroundColor(CruziTheme.textPrimary)
                    }
                    .padding(16)
                    .background(CruziTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(CruziTheme.border, lineWidth: 1)
                    )

                    VStack(spacing: 12) {
                        paymentField("Card number", text: $cardNumber, numberPad: true)
                        HStack(spacing: 12) {
                            paymentField("MM/YY", text: $expiry)
                            paymentField("CVC", text: $cvc, secure: true)
                        }
                    }

                    Button {
                        onComplete()
                        dismiss()
                    } label: {
                        Text("Save card & request ride")
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(CruziTheme.neonGreen)
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(GreenButtonStyle())

                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                }
                .padding(20)
                .padding(.bottom, 32)
            }
            .background(CruziTheme.background)
            .navigationTitle("Payment")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(CruziTheme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var tripSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Trip")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(CruziTheme.textSecondary)
            Text("\(ride.pickupLocation) → \(ride.dropoffLocation)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(CruziTheme.textPrimary)
            HStack {
                Text(ride.driver.name)
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                Spacer()
                Text("$\(String(format: "%.0f", ride.price))")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(CruziTheme.neonGreen)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(CruziTheme.border, lineWidth: 1)
        )
    }

    private func paymentField(
        _ placeholder: String,
        text: Binding<String>,
        numberPad: Bool = false,
        secure: Bool = false
    ) -> some View {
        Group {
            if secure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .font(.system(size: 15))
        .foregroundColor(CruziTheme.textPrimary)
        #if os(iOS)
        .keyboardType(numberPad ? .numberPad : .default)
        #endif
        .padding(14)
        .background(CruziTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(CruziTheme.border, lineWidth: 1)
        )
    }
}
